import assert from "node:assert/strict"

const storageKey = "pudica-schedule-viewer-test"
const storedSchedule = `{}
  :tasks $ {}
    |task-1 $ {}
      :id |task-1
      :text |Write-tests
      :created-time 1700000000000
      :done-time nil
      :archived-time 1700000001000
  :archives $ {}`

const entries = new Map([[storageKey, storedSchedule]])
const localStorage = {
  get length() { return entries.size },
  getItem(key) {
    return entries.get(key) ?? null
  },
  key(index) { return [...entries.keys()][index] ?? null },
  setItem(key, value) { entries.set(key, value) },
  removeItem(key) { entries.delete(key) },
  clear() { entries.clear() },
}

globalThis.window = { localStorage }
globalThis.localStorage = localStorage

const { storage_get } = await import("../js-out/js-ffi.browser.mjs")
const calcit = await import("../js-out/calcit.core.mjs")
const { $ednParseValue } = await import("../js-out/$runtime.mjs")
const { decode_schedule, parse_schedule_document, try_parse_schedule_document } = await import("../js-out/app.schema.mjs")

const raw = calcit.option_$o_unwrap_or(storage_get(storageKey), "")
const parsedRes = $ednParseValue(raw)
assert.equal(parsedRes.tag, "ok")
const parsed = parsedRes.fields[0]
const schedule = decode_schedule(parsed)
const decoded = calcit.format_cirru_edn(schedule)
const tags = calcit.init_tags(["tasks", "archives"])
const get = (value, key) => calcit.option_$o_unwrap(calcit.get(value, key))
const task = get(get(schedule, tags.tasks), "task-1")
assert.equal(task.id, "task-1")
const malformedRes = $ednParseValue(`{} (:tasks ({} (1 ({})))) (:archives ({}))`)
assert.equal(malformedRes.tag, "ok")
assert.throws(() => decode_schedule(malformedRes.fields[0]), /Expected a string task key/)

assert.match(decoded, /%\{} 'Schedule/)
assert.match(decoded, /%\{} 'Task/)
assert.match(decoded, /%:: 'Option 'none/)
assert.match(decoded, /%:: 'Option 'some 1700000001000/)
assert.equal(
  calcit.option_$o_unwrap_or(storage_get("missing-test-key"), "missing"),
  "missing",
)

const nominalStore = `%{} 'Store
  :archives $ {}
    |arch-1 $ %{} 'Task
      :archived-time $ %:: 'Option 'some 1700000002000
      :created-time 1700000000000
      :done-time $ %:: 'Option 'some 1700000001000
      :done? true
      :id |arch-1
      :sort-id |a0
      :text |Archived-task
  :dragging-id |
  :dropping-id |
  :pointer 0
  :states $ {}
    :editor $ {} (:text |draft) (:cursor $ [] :editor) (:open? true) (:count 1)
  :tasks $ {}
    |task-2 $ %{} 'Task
      :archived-time $ %:: 'Option 'none
      :created-time 1700000000000
      :done-time $ %:: 'Option 'none
      :done? false
      :id |task-2
      :sort-id |b0
      :text |Active-task`

const nominalRes = try_parse_schedule_document(nominalStore)
assert.equal(nominalRes.tag, "ok")
const nominalDoc = parse_schedule_document(nominalStore)
const nominalSchedule = nominalDoc.schedule
const nominalTask = get(nominalSchedule.tasks, "task-2")
assert.equal(nominalTask.id, "task-2")
assert.equal(nominalTask.text, "Active-task")
const nominalArchived = get(nominalSchedule.archives, "arch-1")
assert.equal(nominalArchived.id, "arch-1")

const invalidRes = try_parse_schedule_document("%{} 'UnknownStore (:x 1)")
assert.equal(invalidRes.tag, "err")
const invalidPlainRes = try_parse_schedule_document("do |not-a-map")
assert.equal(invalidPlainRes.tag, "err")

console.log("storage read, parse, nominal store, and strict legacy decoding passed")
