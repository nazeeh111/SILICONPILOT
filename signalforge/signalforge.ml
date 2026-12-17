type operation = Fir | Correlate

type program =
  { op : operation; taps : int list; decimate : int; max_error_q8 : int
  ; clock_mhz : int; min_msps : int; max_latency : int
  ; max_comb : int; max_dsp : int }

type config = { frac : int; lanes : int; staged : bool; depth : int }

let check name lo hi x =
  if x < lo || x > hi then
    invalid_arg (Printf.sprintf "%s outside [%d,%d]" name lo hi)

let validate p =
  check "tap count" 1 16 (List.length p.taps);
  List.iter (check "tap" (-256) 256) p.taps;
  check "decimate" 1 16 p.decimate;
  check "clock_mhz" 1 1000 p.clock_mhz;
  check "min_msps" 1 1000 p.min_msps;
  check "max_latency" 1 100000 p.max_latency;
  check "max_comb" 0 1000000 p.max_comb;
  check "max_dsp" 0 100000 p.max_dsp;
  check "max_error_q8" 0 1000000 p.max_error_q8

let parse (json : Yojson.Basic.t) =
  let open Yojson.Basic.Util in
  let fields = ["op";"taps";"decimate";"clock_mhz";"min_msps";"max_latency";
                "max_error_q8";"max_comb";"max_dsp"] in
  if List.sort compare (keys json) <> List.sort compare fields then
    invalid_arg ("expected exactly " ^ String.concat ", " fields);
  let int k = member k json |> to_int in
  let op = match member "op" json with
    | `String "fir" -> Fir
    | `String "correlate" -> Correlate
    | _ -> invalid_arg "op must be fir or correlate" in
  let p =
    { op; taps = member "taps" json |> to_list |> List.map to_int
    ; decimate = int "decimate"; max_error_q8 = int "max_error_q8"
    ; clock_mhz = int "clock_mhz"; min_msps = int "min_msps"
    ; max_latency = int "max_latency"; max_comb = int "max_comb"
    ; max_dsp = int "max_dsp" } in
  validate p; p

let groups p c = (List.length p.taps + c.lanes - 1) / c.lanes
let latency p c = groups p c + Bool.to_int c.staged + 1
let period p c = p.decimate + latency p c - 1
let scale c = 1 lsl (8 - c.frac)
let quantize c x =
  let unit = scale c in
  let magnitude = (abs x + unit / 2) / unit in
  if x < 0 then -magnitude else magnitude

let bound p c =
  128 * List.fold_left (fun acc x ->
    acc + abs (x - quantize c x * scale c)) 0 p.taps

let failures p c =
  validate p;
  check "frac" 0 8 c.frac;
  check "lanes" 1 (List.length p.taps) c.lanes;
  check "depth" 1 2 c.depth;
  List.filter_map (fun (bad,name) -> if bad then Some name else None)
    [ bound p c > p.max_error_q8, "max_error_q8"
    ; latency p c > p.max_latency, "max_latency"
    ; p.clock_mhz * p.decimate < p.min_msps * period p c, "min_msps" ]

let report p c : Yojson.Basic.t =
  let failed = failures p c in
  let rate = float p.clock_mhz /. float (period p c) in
  `Assoc
    [ "frac", `Int c.frac; "lanes", `Int c.lanes; "staged", `Bool c.staged
    ; "depth", `Int c.depth
    ; "coefficients", `List (List.map (fun x -> `Int (quantize c x)) p.taps)
    ; "bound_q8", `Int (bound p c); "latency", `Int (latency p c)
    ; "input_msps", `Float (rate *. float p.decimate)
    ; "output_msps", `Float rate
    ; "failed", `List (List.map (fun s -> `String s) failed)
    ; "physical", `String "unchecked until route" ]

let circuit p c =
  if failures p c <> [] then invalid_arg "unsatisfied arithmetic or schedule";
  let open Hardcaml.Signal in
  let clk = input "clk" 1 and rst = input "rst" 1 in
  let spec = Hardcaml.Reg_spec.create ~clock:clk ~clear:rst () in
  let sample = input "in_data" 8 and valid = input "in_valid" 1 in
  let sink = input "out_ready" 1 in
  let n = List.length p.taps and steps = groups p c in
  let coeff = Array.of_list (List.map (quantize c)
      (match p.op with Fir -> p.taps | Correlate -> List.rev p.taps)) in
  (* Count down accepted samples. Zero-initialized age counts up to N-1.
     For D>N, use a separate skip counter after the window fills. *)
  let take = wire 1 and push = wire 1 in
  let age = reg_fb spec ~width:5 ~enable:take ~f:(fun x ->
      mux2 (x ==:. (n-1)) x (x +:. 1)) in
  let primed = age ==:. (n-1) in
  let skip = reg_fb spec ~width:4 ~enable:(take &: primed) ~f:(fun x ->
      mux2 (x ==:. 0) (of_int ~width:4 (p.decimate-1)) (x -:. 1)) in
  let start = take &: primed &: (skip ==:. 0) in
  let history = Array.make n sample in
  for i = 0 to n-1 do
    history.(i) <- reg spec ~enable:take (if i=0 then sample else history.(i-1))
  done;
  let busy = reg_fb spec ~width:1 ~f:(fun x -> start |: (x &: ~:push)) in
  let index = reg_fb spec ~width:5 ~f:(fun x ->
      mux2 busy (x +:. 1) (zero 5)) in
  let running = busy &: (index <:. steps) in
  let last = busy &: (index ==:. (steps-1)) in
  (* One signed multiplier per lane, selecting both operands by group. *)
  let pick f = match List.init steps f with [x] -> x | xs -> mux index xs in
  let w = 16 + c.frac in
  let product lane =
    let offset g = g * c.lanes + lane in
    let x = pick (fun g -> history.(min (offset g) (n-1))) in
    let k = pick (fun g ->
        let i = offset g in
        of_int ~width:(c.frac+2) (if i < n then coeff.(i) else 0)) in
    sresize (x *+ k) w in
  let subtotal = List.fold_left ( +: ) (zero w) (List.init c.lanes product) in
  let stage s = if c.staged then reg spec s else s in
  let addend = stage subtotal in
  let acc = reg_fb spec ~width:w ~f:(fun x ->
      mux2 start (zero w) (mux2 (stage running) (x +: addend) x)) in
  assign push (stage last);
  let sum = acc +: addend in
  let result = if c.frac=8 then sum else concat_msb [sum;zero (8-c.frac)] in
  (* A job reserves its output slot on admission. A full FIFO may pop
     concurrently with admission, never with an unreserved write. *)
  let pop = wire 1 in
  let count = reg_fb spec ~width:2 ~f:(fun x ->
      (x +: uresize push 2) -: uresize pop 2) in
  let available = ~:rst &: ~:(count ==:. 0) in
  assign pop (available &: sink);
  let ready = ~:rst &: ~:busy &: (pop |: (count <:. c.depth)) in
  assign take (ready &: valid);
  let tail = reg spec ~enable:push result in
  let front = if c.depth=1 then tail else
      reg_fb spec ~width:24 ~f:(fun x ->
        mux2 (pop &: (count ==:. 2)) tail
          (mux2 (push &: (pop |: (count ==:. 0))) result x)) in
  Hardcaml.Circuit.create_exn ~name:"signalforge_top"
    [ output "in_ready" ready; output "out_valid" available; output "out_data" front ]
