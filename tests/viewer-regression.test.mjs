import assert from "node:assert/strict";
import { test } from "node:test";
import dayjs from "dayjs";
import weekOfYear from "dayjs/plugin/weekOfYear.js";
import axios from "axios";
import * as c from "../js-out/calcit.core.mjs";
import { $ednParseValue } from "../js-out/$runtime.mjs";
import { Op, decode_schedule, decode_task_edn, parse_schedule_document, store, try_parse_schedule_document } from "../js-out/app.schema.mjs";
import { updater } from "../js-out/app.updater.mjs";
import { comp_container } from "../js-out/app.comp.container.mjs";
import { comp_viewer, comp_time, format_duration, get_done_time, format_dayjs } from "../js-out/app.comp.viewer.mjs";
import { event__GT_edn } from "../js-out/respo.util.format.mjs";
import { make_string } from "../js-out/respo.render.html.mjs";
import { component_$q_, component_tree } from "../js-out/respo.util.detect.mjs";
import { begin_upload, upload_schedule_$x_ } from "../js-out/app.comp.nav.mjs";
dayjs.extend(weekOfYear);
const t = c.init_tags(["tasks", "archives", "id", "text", "created-time", "done-time", "archived-time", "content", "schedule", "original", "router", "name", "viewer", "states", "cursor", "data", "editor", "value", "event", "children", "input", "click", "node", "messages", "hydrate-storage"]);
const map = c._$n__$M_;
const field = (v, key) => c.option_$o_unwrap(c.get(v, key));
const parseEdn = (src) => {
  const res = $ednParseValue(src);
  assert.equal(res.tag, "ok", `failed to parse EDN: ${src}`);
  return res.fields[0];
};
const taskEdn = (id, text, done = null) =>
  `{} (:id |${id}) (:text "|${text}") (:created-time ${Date.UTC(2024, 0, 1, 12)}) (:done-time ${done === null ? "nil" : done}) (:archived-time nil)`;
const contentEdnText = () => `{}
  :tasks $ {}
    |active $ ${taskEdn("active", "active fixture")}
  :archives $ {}
    |archived $ ${taskEdn("archived", "archived fixture", Date.UTC(2024, 0, 3, 12))}`;
function handler(node, kind) {
  if (node && typeof node === "object" && "__enum" in node) {
    if (node.tag === "none") return;
    return handler(node.fields[0], kind);
  }
  if (component_$q_(node)) return handler(c.option_$o_unwrap(component_tree(node)), kind);
  const event = c.get(node, t.event);
  if (c.option_$o_some_$q_(event)) {
    const fn = c.get(c.option_$o_unwrap(event), kind);
    if (c.option_$o_some_$q_(fn)) return c.option_$o_unwrap(fn);
  }
  const children = c.get(node, t.children);
  if (c.option_$o_some_$q_(children)) for (const pair of Array.from(c.option_$o_unwrap(children))) {
    const found = handler(field(pair, t.node), kind);
    if (found) return found;
  }
}
test("decode validates all task fields and rejects malformed storage", () => {
  const decoded = decode_schedule(parseEdn(contentEdnText()));
  assert.match(c.format_cirru_edn(decoded), /Schedule/);
  for (const invalid of ["do |not-a-map", "{}", "{} (:tasks ({} (|bad ({} (:id |bad))))) (:archives ({}))"]) {
    assert.throws(() => decode_schedule(parseEdn(invalid)));
  }
  assert.throws(() => decode_schedule(parseEdn(`{} (:tasks ({} (42 (${taskEdn("bad", "text")})))) (:archives ({}))`)), /string task key/);
  assert.throws(() => decode_schedule(parseEdn(`{} (:tasks ({})) (:archives ([]))`)), /task map/);
  assert.throws(() => decode_task_edn(parseEdn(`{} (:id |bad) (:text |text) (:created-time 0) (:done-time |not-a-timestamp) (:archived-time nil)`)));
});
test("active and archived tasks render with year grouping", () => {
  const html = make_string(comp_viewer(decode_schedule(parseEdn(contentEdnText()))));
  for (const text of ["active fixture", "archived fixture", "2024", "week"]) assert.ok(html.includes(text), text);
  assert.match(make_string(comp_viewer(decode_schedule(parseEdn("{} (:tasks ({})) (:archives ({}))")))), /Tasks/);
});
test("week heading matches displayed weekdays and included weekend cards", () => {
  const renderDay = (date) => {
    const done = dayjs(`${date}T12:00:00`).valueOf();
    return make_string(comp_viewer(decode_schedule(parseEdn(`{} (:tasks ({})) (:archives ({} (|fixture (${taskEdn("fixture", "week fixture", done)}))))`))));
  };
  const weekday = renderDay("2024-01-03");
  assert.match(weekday, /week 1 \(1\)/);
  assert.match(weekday, /2024-01-01 ~ 2024-01-05/);
  assert.doesNotMatch(weekday, /1th week/);
  const saturday = renderDay("2024-01-06");
  assert.match(saturday, /2024-01-01 ~ 2024-01-06/);
  const sunday = renderDay("2023-12-31");
  assert.match(sunday, /2023-12-31 ~ 2024-01-05/);
  const bothSrc = `{} (:tasks ({})) (:archives ({} (|sun (${taskEdn("sun", "Sunday", dayjs("2024-01-07T12:00:00").valueOf())})) (|sat (${taskEdn("sat", "Saturday", dayjs("2024-01-13T12:00:00").valueOf())}))))`;
  assert.match(make_string(comp_viewer(decode_schedule(parseEdn(bothSrc)))), /2024-01-07 ~ 2024-01-13/);
});
test("optional times preserve placeholder and inclusive duration semantics", () => {
  assert.match(make_string(comp_time(field(decode_task_edn(parseEdn(taskEdn("none", "fallback"))), t["done-time"]))), /\?\?:\?\?/);
  const decoded = decode_task_edn(parseEdn(taskEdn("done", "duration", Date.UTC(2024, 0, 3, 12))));
  assert.equal(format_duration(decoded), "3d");
  assert.equal(format_dayjs(get_done_time(decode_task_edn(parseEdn(taskEdn("none", "fallback")))), "YYYY-MM-DD"), "2021-01-01");
});
test("editor input and submit dispatch Enum content and router updates", () => {
  const text = contentEdnText();
  let db = store;
  const dispatch = (...args) => {
    assert.equal(args.length, 1);
    db = updater(db, args[0], "fixture", 0);
  };
  const input = handler(comp_container(db), t.input);
  assert.equal(typeof input, "function");
  input(event__GT_edn({ type: "input", target: { value: text } }), dispatch);
  const submit = handler(comp_container(db), t.click);
  assert.equal(typeof submit, "function");
  submit(null, dispatch);
  assert.equal(field(field(db, t.router), t.name), t.viewer);
  assert.equal(field(field(db, t.content), t.original), text);
  assert.ok(c._$e_(field(field(db, t.content), t.schedule), decode_schedule(parseEdn(text))));
});
test("invalid editor content leaves the previous document and route intact", () => {
  let db = store;
  const dispatch = op => { db = updater(db, op, "fixture", 0); };
  const input = handler(comp_container(db), t.input);
  input(event__GT_edn({ type: "input", target: { value: "do |invalid" } }), dispatch);
  const draft = db;
  assert.throws(() => handler(comp_container(db), t.click)(null, dispatch));
  assert.equal(db, draft);
});
test("nested editor state changes preserve content and routing", () => {
  const doc = parse_schedule_document(contentEdnText());
  const original = { ...store, content: doc };
  const hydrated = updater(store, c._PCT__$o__$o_(Op, t["hydrate-storage"], original), "fixture", 0);
  assert.ok(c._$e_(hydrated, original));
  const draftOp = c._PCT__$o__$o_(Op, t.states, [t.editor], map(t.text, "draft"));
  const next = updater(original, draftOp, "fixture", 0);
  assert.ok(c._$e_(field(next, t.content), field(original, t.content)));
  assert.ok(c._$e_(field(next, t.router), field(original, t.router)));
  assert.equal(field(field(field(field(next, t.states), t.editor), t.data), t.text), "draft");
});

test("upload bridge checks the Promise and preserves raw content and rejection", async () => {
  const originalAdapter = axios.defaults.adapter;
  const rawText = `{}
  :export-metadata "|原始存档 031 🐈"
  :tasks $ {}
    |active $ ${taskEdn("active", "active fixture")}
  :archives $ {}
    |archived $ ${taskEdn("archived", "archived fixture", Date.UTC(2024, 0, 3, 12))}`;
  const calls = [];
  try {
    // Capture before Axios selects any network transport; no real request is sent.
    axios.defaults.adapter = async config => {
      calls.push(config);
      return { data: {}, status: 200, statusText: "OK", headers: {}, config };
    };
    const document = parse_schedule_document(rawText);
    const pending = begin_upload(document);
    assert.equal(typeof pending.then, "function");
    assert.equal(typeof pending.catch, "function");
    await pending;
    assert.equal(calls.length, 1);
    assert.equal(calls[0].method, "post");
    assert.equal(calls[0].url, "https://data-backs.chenyong.life/data/pudica-schedule-viewer");
    const payload = JSON.parse(calls[0].data);
    assert.equal(payload["export-metadata"], "原始存档 031 🐈");
    assert.equal(payload.tasks.active.text, "active fixture");
    assert.equal(payload.archives.archived.text, "archived fixture");
    const failure = new Error("synthetic upload rejection");
    axios.defaults.adapter = async () => { throw failure; };
    await assert.rejects(upload_schedule_$x_(document), error => error === failure);
  } finally {
    axios.defaults.adapter = originalAdapter;
  }
});

test("nominal pudica-schedule %{} 'Store EDN parses, renders, and uploads cleanly", async () => {
  const nominalStoreText = `%{} 'Store
  :tasks $ {}
    |active $ %{} 'Task
      :id |active
      :text "|nominal active"
      :done? false
      :sort-id |a0
      :created-time ${Date.UTC(2024, 0, 1, 12)}
      :done-time $ %:: 'Option 'none
      :archived-time $ %:: 'Option 'none
  :pointer 0
  :dragging-id |
  :dropping-id |
  :states $ {}
  :archives $ {}
    |archived $ %{} 'Task
      :id |archived
      :text "|nominal archived"
      :done? true
      :sort-id |b0
      :created-time ${Date.UTC(2024, 0, 1, 12)}
      :done-time $ %:: 'Option 'some ${Date.UTC(2024, 0, 3, 12)}
      :archived-time $ %:: 'Option 'some ${Date.UTC(2024, 0, 4, 12)}`;

  const res = try_parse_schedule_document(nominalStoreText);
  assert.equal(res.tag, "ok");
  const document = parse_schedule_document(nominalStoreText);
  const html = make_string(comp_viewer(field(document, t.schedule)));
  assert.ok(html.includes("nominal active"));
  assert.ok(html.includes("nominal archived"));

  const originalAdapter = axios.defaults.adapter;
  const calls = [];
  try {
    axios.defaults.adapter = async config => {
      calls.push(config);
      return { data: {}, status: 200, statusText: "OK", headers: {}, config };
    };
    await begin_upload(document);
    assert.equal(calls.length, 1);
    const payload = JSON.parse(calls[0].data);
    assert.equal(payload.tasks.active.text, "nominal active");
    assert.equal(payload.tasks.active["done-time"], null);
    assert.equal(payload.archives.archived.text, "nominal archived");
    assert.equal(payload.archives.archived["done-time"], Date.UTC(2024, 0, 3, 12));
  } finally {
    axios.defaults.adapter = originalAdapter;
  }
});
