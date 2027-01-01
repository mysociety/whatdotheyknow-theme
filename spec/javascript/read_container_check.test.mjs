import fs from "fs";
import vm from "vm";

const source = fs.readFileSync(
    new URL("../../app/assets/javascripts/read_container.js", import.meta.url),
    "utf8"
);
const start = source.indexOf("function contentIsRead");
if (start < 0) {
    throw new Error("contentIsRead was not found");
}
let depth = 0;
let end = start;
for (let i = source.indexOf("{", start); i < source.length; i += 1) {
    if (source[i] === "{") depth += 1;
    if (source[i] === "}") depth -= 1;
    if (depth === 0) {
        end = i + 1;
        break;
    }
}
const sandbox = {};
vm.runInNewContext(
    `${source.slice(start, end)}\nthis.contentIsRead = contentIsRead;`,
    sandbox
);
const { contentIsRead } = sandbox;

function assert(condition, message) {
    if (!condition) {
        throw new Error(message);
    }
}

assert(contentIsRead(0, 0, 0) === false, "unlaid-out box is not read");
assert(contentIsRead(400, 0, 400) === true, "rules that fit are read");
assert(contentIsRead(800, 0, 400) === false, "unscrolled overflow is not read");
assert(contentIsRead(800, 390, 400) === true, "within 10px of the end is read");
assert(contentIsRead(800, 389, 400) === false, "11px short of the end is not read");

console.log("contentIsRead checks passed");
