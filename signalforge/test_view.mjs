// Exercise the generated offline report's control logic without a browser.
import assert from "node:assert/strict";
import {execFileSync} from "node:child_process";
import vm from "node:vm";

class Element {
  children = [];
  style = {};
  selectedIndex = 0;
  get valueAsNumber() { return Number(this.value); }
  append(child) { this.children.push(child); }
  replaceChildren() { this.children = []; }
  insertRow() { const r = new Element(); this.append(r); return r; }
  insertCell() { return this.insertRow(); }
  setAttribute(name,value) { this[name] = value; }
}
const elements = new Map();
function element(name) {
  if (!elements.has(name)) elements.set(name,new Element());
  return elements.get(name);
}
const buttons = () => element("tbody").children.map(r=>r.children[0].children[0]);
const document = {
  getElementById:element, querySelector:element, querySelectorAll:buttons,
  createElement:()=>new Element(),
};
const html = execFileSync("python3",["workbench.py","evidence/thin/results.json",
                                     "evidence/match/results.json"],{encoding:"utf8"});
vm.runInNewContext(html.split("<script>")[1].split("</script>")[0],{document});
assert.equal(buttons().length,14);
buttons()[1].onclick();
assert.equal(element("name").textContent,"sequential-1");
element("budget").value = 0;
element("budget").oninput();
assert.equal(element("count").textContent,"0 of 14 fit");
element("case").selectedIndex=1;
element("case").onchange();
assert.match(element("program").textContent,/correlate/);
assert.equal(element("count").textContent,"14 of 14 fit");
element("error").value=0;
element("error").oninput();
assert.match(element("status").textContent,/error filter/);
