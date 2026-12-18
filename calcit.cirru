
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:description |) (:init-fn 'app.main/main!) (:mode :js) (:reload-fn 'app.main/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |respo.calcit/ |respo-ui.calcit/ |js-ffi/
      :type-slots $ {} $ :dispatch-op 'app.schema/Op
  :files $ {}
    'app.comp.container $ %{} 'FileEntry
      :defs $ {} $ 'comp-container
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (store)
            let
                states $ :states store
                router $ :router store
                route-name $ :name router
                editor-state $ match (.get states :editor)
                  (:some branch)
                    match branch
                      (Map m)
                        match (.get m :data)
                          (:some data-node)
                            match data-node
                              (Map dm)
                                match (.get dm :text)
                                  (:some t)
                                    match t
                                      (String s)
                                        {} $ :text s
                                      _ $ {} $ :text |
                                  (:none)
                                    {} $ :text |
                              _ $ {} $ :text |
                          (:none)
                            {} $ :text |
                      _ $ {} $ :text |
                  (:none)
                    {} $ :text |
                editor-cursor $ assert-type ([] :editor) (List respo.schema/CoordKey)
              div
                {} $ :class-name $ str-spaced css/global css/fullscreen css/column
                match route-name
                  :home $ assert-type (comp-editor editor-cursor editor-state) respo.schema/ChildNode
                  :viewer $ assert-type
                    comp-viewer $ :schedule $ :content store
                    , respo.schema/ChildNode
                  _ $ assert-type (<> |Unknown) respo.schema/ChildNode
                comp-nav route-name
                comp-upload $ :content store
                if dev?
                  Some $ comp-inspect |Store store $ {}
                  , None
          :examples $ []
          :schema $ quote $ Fn app.schema/Store (-> respo.schema/Component)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.container
          :require
            respo.util.format :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp >> <> div button textarea span
            respo.comp.space :refer $ =<
            respo.comp.inspect :refer $ comp-inspect
            app.config :refer $ dev?
            app.comp.nav :refer $ comp-nav comp-upload
            app.comp.editor :refer $ comp-editor
            app.comp.viewer :refer $ comp-viewer
            respo-ui.css :as css
    'app.comp.editor $ %{} 'FileEntry
      :defs $ {}
        'comp-editor $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-editor (cursor state)
            div
              {}
                :class-name $ str-spaced css/flex css/flex
                :style $ {} $ :padding |16px
              textarea $ {}
                :value $ .unwrap $ get state :text
                :placeholder $ .unwrap $ get state :text
                :class-name css-textbox
                :on-input $ fn (e d!)
                  hint-fn $ Fn respo.schema/RespoEvent
                    Fn schema/Op $ -> Unit
                    -> Unit
                  d! $ schema/Op :states cursor $ assoc state :text
                    decode-map-as (:value e) 'String
                  , &unit
              space-x 0
              div ({})
                button
                  {} (:class-name css/button)
                    :on-click $ fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn schema/Op (-> Unit) (:features :io :state)
                        -> Unit
                        :features :io :state
                      d! $ schema/Op :content $ schema/parse-schedule-document
                        .unwrap $ get state :text
                      d! $ schema/Op :router $ schema/Router :name :viewer
                      , &unit
                  <> |Submit
          :examples $ []
          :schema $ quote $ Fn (List respo.schema/CoordKey) (Map Tag String) (-> respo.schema/Component)
        'css-textbox $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-textbox
            {} $ |$0 $ {} (:outline :none)
              :border $ str "|1px solid " $ hsl 0 0 80
              :font-size 12
              :font-family ui/font-code
              :border-radius |4px
              :padding 8
              :min-width 240
              :vertical-align :top
              :width |100%
              :height 400
              :line-height |1.6em
              :white-space :nowrap
          :examples $ []
          :schema $ quote String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.editor
          :require
            respo.util.format :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp <> div button textarea span
            respo.comp.space :refer $ space-x
            respo-ui.comp.icon :refer $ comp-icon
            respo.css :refer $ defstyle
            respo-ui.css :as css
            app.schema :as schema
    'app.comp.nav $ %{} 'FileEntry
      :defs $ {}
        'begin-upload $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn begin-upload (content)
            let
                upload-fn $ js-cast uploadSchedule $ Fn JsObject (-> js-ffi.shared/PromiseHost) (:features :js-ffi)
                json-text $ match
                  edn:parse $ :original content
                  (:ok parsed)
                    json:stringify $ schema/edn->json parsed
                  (:err _)
                    json:stringify $ schema/schedule->json $ :schedule content
                parse-fn $ js-cast js/JSON.parse $ Fn String (-> JsObject) (:features :js-ffi)
              upload-fn $ parse-fn json-text
          :examples $ []
          :schema $ quote $ Fn schema/ScheduleDocument (-> js-ffi.shared/PromiseHost) (:features :js-ffi)
        'comp-link $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-link (page icon active?)
            div
              {} (:class-name css-icon)
                :style $ if active?
                  {} $ :color |black
                  {}
                :on-click $ fn (e d!)
                  hint-fn $ Fn respo.schema/RespoEvent
                    Fn schema/Op (-> Unit) (:features :io :state)
                    -> Unit
                    :features :io :state
                  d! $ schema/Op :router $ schema/Router :name page
              <> $ if (= icon :code) |Edit |View
          :examples $ []
          :schema $ quote $ Fn Tag Tag Bool (-> respo.schema/Component)
        'comp-nav $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-nav (current-page)
            div
              {} $ :class-name css-nav
              space-x 8
              comp-link :home :code $ = current-page :home
              space-x 8
              comp-link :viewer :monitor $ = current-page :viewer
          :examples $ []
          :schema $ quote $ Fn Tag (-> respo.schema/Component)
        'comp-upload $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-upload (content)
            div
              {}
                :class-name $ str-spaced css-icon css-place-upload
                :on-click $ fn (e d!)
                  hint-fn $ Fn respo.schema/RespoEvent
                    Fn schema/Op (-> Unit) (:features :io :state)
                    -> Unit
                    :async
                    :features :io :js-ffi :state
                  calcit.js/js-await $ upload-schedule! content
                  , &unit
              <> |Upload
          :examples $ []
          :schema $ quote $ Fn schema/ScheduleDocument (-> respo.schema/Component) (:features :js-ffi)
        'css-icon $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-icon
            {} $ |$0 $ {} (:margin |8) (:font-size 16) (:cursor :pointer)
              :color $ hsl 0 0 70
          :examples $ []
          :schema $ quote String
        'css-nav $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-nav
            {} $ |$0 $ {} (:display |flex) (:align-items |stretch) (:flex-direction |row) (:position :absolute) (:bottom 0) (:right 0) (:padding 8) (:justify-content :flex-end)
              :background-color $ hsl 0 0 96
              :gap 4
          :examples $ []
          :schema $ quote String
        'css-place-upload $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-place-upload
            {} $ |$0 $ {} (:position :absolute) (:top 8) (:right 8)
          :examples $ []
          :schema $ quote String
        'upload-schedule! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn upload-schedule! (content) (hint-fn Async)
            calcit.js/js-await $ begin-upload content
            , &unit
          :examples $ []
          :schema $ quote $ Fn schema/ScheduleDocument (-> Unit) (:features :js-ffi) (:async)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.nav
          :require
            respo.util.format :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp >> <> div button textarea span
            respo.comp.space :refer $ space-x
            respo.css :refer $ defstyle
            |../upload.mjs :refer $ uploadSchedule
            app.schema :as schema
    'app.comp.viewer $ %{} 'FileEntry
      :defs $ {}
        'DayjsHost $ %{} 'CodeEntry (:doc "|Typed Dayjs methods used by schedule rendering.")
          :code $ quote $ deftrait DayjsHost
            .format $ Fn app.comp.viewer/DayjsHost String $ -> String
            .year $ Fn app.comp.viewer/DayjsHost $ -> Number
            .week $ Fn app.comp.viewer/DayjsHost $ -> Number
            .day $ Fn app.comp.viewer/DayjsHost $ -> Number
            .startOf $ Fn app.comp.viewer/DayjsHost String $ -> app.comp.viewer/DayjsHost
            .add $ Fn app.comp.viewer/DayjsHost Number String $ -> app.comp.viewer/DayjsHost
            .diff $ Fn app.comp.viewer/DayjsHost app.comp.viewer/DayjsHost String $ -> Number
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:add |add) (:day |day) (:diff |diff) (:format |format) (:startOf |startOf) (:week |week) (:year |year)
          :schema $ quote Trait
        'DayjsInput $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion DayjsInput Number String
          :examples $ []
          :schema $ quote UnionDef
        'ScheduleRowItem $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion ScheduleRowItem String Number respo.schema/Element respo.schema/Component
          :examples $ []
          :schema $ quote UnionDef
        'add-days $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn add-days (value amount) (value .add amount |day)
          :examples $ []
          :schema $ quote $ Fn DayjsHost Number (-> DayjsHost) (:features :js-ffi)
        'by-larger $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn by-larger (x y) (&compare y x)
          :examples $ []
          :schema $ quote $ Fn Number Number (-> Number)
        'by-latest-task $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn by-latest-task (task-a task-b)
            let
                done-a $ .unwrap-or (:done-time task-a) 0
                done-b $ .unwrap-or (:done-time task-b) 0
                archived-a $ .unwrap-or (:archived-time task-a) 0
                archived-b $ .unwrap-or (:archived-time task-b) 0
                ret $ if (= done-b done-a) (< archived-b archived-a) (< done-b done-a)
              if ret -1 1
          :examples $ []
          :schema $ quote $ Fn schema/Task schema/Task (-> Number)
        'comp-active-tasks $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-active-tasks (tasks)
            list->
              {} $ :style $ {} (:padding "|4px 8px")
                :background-color $ hsl 20 80 97
                :border $ str "|1px solid " $ hsl 20 80 84
                :border-radius |0px
              -> tasks (distinct-values) (&set:to-list)
                sort $ fn (task-a task-b)
                  hint-fn $ Fn schema/Task schema/Task $ -> Number
                  &compare (:created-time task-a) (:created-time task-b)
                map $ fn (task)
                  hint-fn $ Fn schema/Task $ -> (List ScheduleRowItem)
                  [] (:id task)
                    div ({})
                      comp-time $ Some $ :created-time task
                      space-x 8
                      <> $ :text task
          :examples $ []
          :schema $ quote $ Fn (Map String schema/Task) (-> respo.schema/Component)
        'comp-day $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-day (day month-date amount)
            div
              {} $ :class-name css-day
              <> $ match day (0 |Sun) (1 |Mon) (2 |Tue) (3 |Wed) (4 |Thu) (5 |Fri) (6 |Sat)
                _ $ str |Invalid: day
              space-x 8
              <> month-date $ {} (:font-size 12)
                :color $ hsl 0 0 0
              space-x 8
              <> (str "|(" amount "|)")
                {} $ :font-size 12
          :examples $ []
          :schema $ quote $ Fn Number String Number (-> respo.schema/Component)
        'comp-day-card $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-day-card (day tasks week-start)
            div
              {} $ :class-name $ str-spaced css/column css-day-card
              comp-day day
                if-let
                  task $ assert-type (first tasks) (Option schema/Task)
                  format-dayjs (get-done-time task) |MM-DD
                  format-dayjs (add-days week-start day) |MM-DD
                .len tasks
              list->
                {} $ :class-name css-tasks-container
                -> tasks (sort by-latest-task)
                  map $ fn (task)
                    hint-fn $ Fn schema/Task $ -> (List ScheduleRowItem)
                    [] (:id task)
                      div
                        {} $ :class-name css-task-item
                        div
                          {} $ :class-name css-task-text
                          <> $ :text task
                        div
                          {} $ :class-name css-task-top
                          comp-time $ :done-time task
                          span
                            {} $ :class-name css-task-duration
                            <> $ format-duration task
          :examples $ []
          :schema $ quote $ Fn Number (List schema/Task) DayjsHost (-> respo.schema/Component)
        'comp-time $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-time (time)
            span
              {} $ :class-name css-time
              match time
                (:some value)
                  <> $ format-dayjs (make-dayjs value) |HH:mm
                (:none) (<> |??:??)
          :examples $ []
          :schema $ quote $ Fn (Option Number) (-> respo.schema/Component)
        'comp-viewer $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-viewer (content)
            let
                tasks $ &set:to-list $ distinct-values (:archives content)
                tasks-by-year $ assert-type
                  group-by tasks $ fn (task)
                    hint-fn $ Fn schema/Task $ -> Number
                    dayjs-year $ get-done-time task
                  Map Number $ List schema/Task
                years $ sort
                  &set:to-list $ keys tasks-by-year
                  , by-larger
              div
                {} $ :style $ {} (:flex 1) (:padding 16) (:overflow :auto) (:padding-bottom 200)
                div
                  {} (:class-name style/css-title)
                    :style $ {} $ :color (hsl 0 0 70)
                  <> |Tasks
                comp-active-tasks $ :tasks content
                space-x 0
                div
                  {} (:class-name style/css-title)
                    :style $ {} $ :color (hsl 0 0 80)
                  <> |Archived
                list->
                  {} $ :class-name css/column
                  map years $ fn (year)
                    hint-fn $ Fn Number $ -> (List ScheduleRowItem)
                    let
                        tasks-in-year $ assert-type
                          .unwrap-or (get tasks-by-year year) ([])
                          List schema/Task
                        tasks-by-week $ assert-type
                          group-by tasks-in-year $ fn (task)
                            hint-fn $ Fn schema/Task $ -> Number
                            dayjs-week $ get-done-time task
                          Map Number $ List schema/Task
                        weeks $ sort
                          &set:to-list $ keys tasks-by-week
                          , by-larger
                      [] year $ div
                        {} $ :class-name css/column
                        comp-year year
                        space-x 8
                        list->
                          {} $ :class-name css/column
                          map weeks $ fn (week)
                            hint-fn $ Fn Number $ -> (List ScheduleRowItem)
                            let
                                tasks-in-week $ assert-type
                                  .unwrap-or (get tasks-by-week week) ([])
                                  List schema/Task
                                tasks-by-day $ assert-type
                                  group-by tasks-in-week $ fn (task)
                                    hint-fn $ Fn schema/Task $ -> Number
                                    dayjs-day $ get-done-time task
                                  Map Number $ List schema/Task
                                days $ -> (range 1 6)
                                  concat $ &set:to-list $ keys tasks-by-day
                                  distinct
                                  sort &compare
                                week-start $ match (first tasks-in-week)
                                  (:some task)
                                    start-of-week $ get-done-time task
                                  (:none) (current-dayjs)
                                amount $ -> days
                                  map $ fn (day)
                                    hint-fn $ Fn Number $ -> Number
                                    .len $ assert-type
                                      .unwrap-or (get tasks-by-day day) ([])
                                      List schema/Task
                                  reduce 0 &+
                              [] week $ div
                                {} (:class-name css/column)
                                  :style $ {} $ :padding-top 16
                                comp-week week amount week-start
                                  .unwrap $ first days
                                  .unwrap $ last days
                                list->
                                  {} $ :class-name css-day-list
                                  -> days (reverse)
                                    map $ fn (day)
                                      hint-fn $ Fn Number $ -> (List ScheduleRowItem)
                                      [] day $ comp-day-card day
                                        assert-type
                                          .unwrap-or (get tasks-by-day day) ([])
                                          List schema/Task
                                        , week-start
          :examples $ []
          :schema $ quote $ Fn schema/Schedule (-> respo.schema/Component)
        'comp-week $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-week (week amount week-start first-day last-day)
            div
              {} $ :class-name css-week
              <> $ str "|week " week "| (" amount "|)"
              space-x 8
              span
                {} $ :style $ {} (:font-size 12)
                  :color $ hsl 0 0 60
                  :font-family ui/font-normal
                <> $ str
                  format-dayjs (add-days week-start first-day) |YYYY-MM-DD
                  , "| ~ " $ format-dayjs (add-days week-start last-day) |YYYY-MM-DD
          :examples $ []
          :schema $ quote $ Fn Number Number DayjsHost Number Number (-> respo.schema/Component)
        'comp-year $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-year (year)
            <> (str year) (str-spaced style/css-title css-year)
          :examples $ []
          :schema $ quote $ Fn Number (-> respo.schema/Component)
        'css-day $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-day
            {} $ |$0 $ {} (:font-weight |300) (:font-family ui/font-fancy) (:font-size 20)
          :examples $ []
          :schema $ quote String
        'css-day-card $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-day-card
            {}
              |$0 $ {} (:padding "|4px 8px")
                :background-color $ hsl 0 0 100
                :flex-shrink |0
                :border $ str "|1px solid " $ hsl 0 0 92
                :box-shadow $ str "|1px 1px 4px " $ hsl 0 0 0 0.1
                :border-radius |6px
                :transition-duration |300ms
                :width 320
                :min-height 72
              |$0:hover $ {} $ :box-shadow
                str "|1px 1px 6px " $ hsl 0 0 0 0.2
          :examples $ []
          :schema $ quote String
        'css-day-list $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-day-list
            {} $ |$0 $ {} (:display |flex) (:align-items :stretch) (:flex-direction |row) (:flex-wrap :wrap) (:border-top "|1px solid #f8f8f8ca") (:padding-top 16) (:padding-left 16) (:gap 16)
          :examples $ []
          :schema $ quote String
        'css-task-duration $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-task-duration
            {} $ |$0 $ {} (:font-size 12)
              :color $ hsl 0 0 70
          :examples $ []
          :schema $ quote String
        'css-task-item $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-task-item
            {} $ |$0 $ {} (:display :flex) (:flex-direction :column) (:margin-bottom 4)
          :examples $ []
          :schema $ quote String
        'css-task-text $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-task-text
            {} $ |$0 $ {} (:flex |1) (:text-align :left) (:line-height |1.4em) (:padding-top 2)
          :examples $ []
          :schema $ quote String
        'css-task-top $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-task-top
            {} $ |$0 $ {} (:display :flex) (:align-items :center) (:gap 8) (:line-height |14px)
          :examples $ []
          :schema $ quote String
        'css-tasks-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-tasks-container
            {} $ |$0 $ {} (:padding-left 4) (:min-width 200) (:display :flex) (:flex-direction :column) (:gap 4)
          :examples $ []
          :schema $ quote String
        'css-time $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-time
            {} $ |$0 $ {} (:font-size 10) (:font-family ui/font-code) (:vertical-align :top)
              :color $ hsl 0 0 70
              :min-width 40
              :display :inline-block
          :examples $ []
          :schema $ quote String
        'css-week $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-week
            {} $ |$0 $ {} (:font-weight |100) (:font-family ui/font-fancy) (:font-size 16)
          :examples $ []
          :schema $ quote String
        'css-year $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-year
            {} $ |$0 $ {}
              :border-bottom $ str "|1px solid " $ hsl 0 0 94
          :examples $ []
          :schema $ quote String
        'current-dayjs $ %{} 'CodeEntry
          :doc "|Create a typed Dayjs value for the current time."
          :code $ quote $ defn current-dayjs ()
            let
                dayjs-fn $ js-cast dayjs $ Fn (-> JsObject) (:features :js-ffi)
              js-cast (dayjs-fn) 'app.comp.viewer/DayjsHost
          :examples $ []
          :schema $ quote $ Fn (-> DayjsHost) (:features :js-ffi)
        'dayjs-day $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dayjs-day (value) (value .day)
          :examples $ []
          :schema $ quote $ Fn DayjsHost (-> Number) (:features :js-ffi)
        'dayjs-week $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dayjs-week (value) (value .week)
          :examples $ []
          :schema $ quote $ Fn DayjsHost (-> Number) (:features :js-ffi)
        'dayjs-year $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dayjs-year (value) (value .year)
          :examples $ []
          :schema $ quote $ Fn DayjsHost (-> Number) (:features :js-ffi)
        'diff-days $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn diff-days (later earlier) (later .diff earlier |day)
          :examples $ []
          :schema $ quote $ Fn DayjsHost DayjsHost (-> Number) (:features :js-ffi)
        'format-dayjs $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn format-dayjs (value pattern) (value .format pattern)
          :examples $ []
          :schema $ quote $ Fn DayjsHost String (-> String) (:features :js-ffi)
        'format-duration $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn format-duration (task)
            let
                done $ get-done-time task
                created $ make-dayjs $ :created-time task
                days $ diff-days done created
              str (+ days 1) |d
          :examples $ []
          :schema $ quote $ Fn schema/Task (-> String)
        'get-done-time $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn get-done-time (task)
            match (:done-time task)
              (:some value) (make-dayjs value)
              (:none) (make-dayjs |2021-01-01)
          :examples $ []
          :schema $ quote $ Fn schema/Task (-> DayjsHost)
        'make-dayjs $ %{} 'CodeEntry
          :doc "|Narrow one Dayjs constructor result to the reviewed host trait."
          :code $ quote $ defn make-dayjs (value)
            match value
              (Number n)
                let
                    dayjs-num $ js-cast dayjs $ Fn Number (-> JsObject) (:features :js-ffi)
                  js-cast (dayjs-num n) 'app.comp.viewer/DayjsHost
              (String s)
                let
                    dayjs-str $ js-cast dayjs $ Fn String (-> JsObject) (:features :js-ffi)
                  js-cast (dayjs-str s) 'app.comp.viewer/DayjsHost
          :examples $ []
          :schema $ quote $ Fn DayjsInput (-> DayjsHost) (:features :js-ffi)
        'start-of-week $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn start-of-week (value) (value .startOf |week)
          :examples $ []
          :schema $ quote $ Fn DayjsHost (-> DayjsHost) (:features :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.viewer
          :require
            respo.util.format :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp >> list-> <> div button textarea span
            respo.comp.space :refer $ space-x
            app.schema :as schema
            respo-ui.comp.icon :refer $ comp-icon
            |dayjs :default dayjs
            app.style :as style
            respo.css :refer $ defstyle
            respo-ui.css :as css
    'app.config $ %{} 'FileEntry
      :defs $ {} $ 'dev?
        %{} 'CodeEntry (:doc |)
          :code $ quote $ def dev?
            let
                mode $ .unwrap-or (get-env |mode) |release
              = mode |dev
          :examples $ []
          :schema $ quote Bool
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.config
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reel schema/store
          :examples $ []
          :schema $ quote $ Ref schema/Store
        'DayjsFactoryHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait DayjsFactoryHost
            .extend! $ Fn app.main/DayjsFactoryHost JsObject $ -> app.main/DayjsFactoryHost
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} $ :extend! |extend
          :schema $ quote Trait
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op)
            when config/dev? $ println |Dispatch: op
            reset! *reel $ updater @*reel op (generate-id!) (now-ms)
            , &unit
          :examples $ []
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            if config/dev? $ calcit.js/load-console-formatter!
            let
                dayjs-host $ js-cast dayjs 'DayjsFactoryHost
                plugin $ unsafe-coerce week-of-year JsObject
              dayjs-host .extend! plugin
            render-app!
            add-watch! *reel :changes $ fn (r p) (render-app!)
            match
              storage-get $ .unwrap-or (get schema/config :storage) |pudica-schedule-viewer
              (:some raw)
                match (schema/try-parse-schedule-document raw)
                  (:ok document)
                    do
                      dispatch! $ schema/Op :content document
                      dispatch! $ schema/Op :router $ schema/Router :name :viewer
                  (:err msg)
                    do (eprintln "|Failed to parse stored schedule:" msg)
                      let
                          hud-str! $ js-cast hud! $ Fn String String (-> Unit) (:features :io :js-ffi)
                        hud-str! |error $ str "|存档加载失败：" msg
              (:none) &unit
            println "|App started."
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def mount-target (query-selector |.app)
          :examples $ []
          :schema $ quote $ Option js-ffi.browser/DomElementHost
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! ()
            if (js-nullish? build-errors)
              do (remove-watch! *reel :changes) (clear-cache!)
                add-watch! *reel :changes $ fn (store prev) (render-app!)
                render-app!
                let
                    hud-str! $ js-cast hud! $ Fn String String (-> Unit) (:features :io :js-ffi)
                  hud-str! |ok~ |Ok
              let
                  hud-val! $ js-cast hud! $ Fn String JsObject (-> Unit) (:features :io :js-ffi)
                hud-val! |error build-errors
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            if-let (target mount-target)
              render! (narrow-element target) (comp-container @*reel)
                fn (raw-op)
                  hint-fn $ Fn schema/Op $ -> Unit
                  dispatch! raw-op
              do (eprintln |Mount-target-not-found.) &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'ssr? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def ssr?
            .some? $ query-selector |meta.respo-ssr
          :examples $ []
          :schema $ quote Bool
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.main
          :require
            respo.core :refer $ render! clear-cache! realize-ssr!
            app.comp.container :refer $ comp-container
            app.updater :refer $ updater
            app.schema :as schema
            |dayjs :default dayjs
            |dayjs/plugin/weekOfYear :default week-of-year
            |./calcit.build-errors :default build-errors
            |bottom-tip :default hud!
            app.config :as config
            js-ffi.browser :refer $ storage-get query-selector
            js-ffi.shared :refer $ now-ms
            respo.ffi.browser :refer $ narrow-element
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'DraftStateValue $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion DraftStateValue String Bool (List respo.schema/CoordKey) (Map respo.schema/CoordKey app.schema/DraftStateValue)
          :examples $ []
          :schema $ quote UnionDef
        'Op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum Op
            :states (List respo.schema/CoordKey) (Map Tag String)
            :content ScheduleDocument
            :router app.schema/Router
            :hydrate-storage app.schema/Store
          :examples $ []
          :schema $ quote EnumDef
        'Router $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Router (:name Tag)
          :examples $ []
          :schema $ quote StructDef
        'Schedule $ %{} 'CodeEntry (:doc "|Decoded active and archived task collections.")
          :code $ quote $ defstruct Schedule
            :tasks $ Map String app.schema/Task
            :archives $ Map String app.schema/Task
          :examples $ []
          :schema $ quote StructDef
        'ScheduleDocument $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ScheduleDocument (:schedule Schedule) (:original String)
          :examples $ []
          :schema $ quote StructDef
        'Store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Store
            :states $ Map respo.schema/CoordKey app.schema/DraftStateValue
            :router app.schema/Router
            :content ScheduleDocument
            :messages $ Map Tag String
          :examples $ []
          :schema $ quote StructDef
        'Task $ %{} 'CodeEntry (:doc "|Task fields used by the schedule viewer.")
          :code $ quote $ defstruct Task (:id String) (:text String) (:created-time Number)
            :done-time $ Option Number
            :archived-time $ Option Number
          :examples $ []
          :schema $ quote StructDef
        'config $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def config
            {} $ :storage |pudica-schedule-viewer
          :examples $ []
          :schema $ quote $ Map Tag String
        'decode-schedule $ %{} 'CodeEntry
          :doc "|Validate legacy parsed storage and construct a typed Schedule."
          :code $ quote $ defn decode-schedule (edn)
            match (try-decode-schedule edn)
              (:ok schedule) schedule
              (:err msg) (raise msg)
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> Schedule)
        'decode-task-edn $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-task-edn (raw)
            match (try-decode-task-edn raw)
              (:ok task) task
              (:err msg) (raise msg)
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> Task)
        'decode-task-map-edn $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-task-map-edn (raw)
            match (try-decode-task-map-edn raw)
              (:ok tasks) tasks
              (:err msg) (raise msg)
          :examples $ []
          :schema $ quote $ Fn EdnValue
            -> $ Map String Task
        'edn->json $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn->json (value)
            match value
              (:nil) (JsonValue :null)
              (:bool b) (JsonValue :bool b)
              (:number n) (JsonValue :number n)
              (:string s) (JsonValue :string s)
              (:tag t) (JsonValue :string t)
              (:symbol s) (JsonValue :string s)
              (:list xs)
                JsonValue :array $ map xs edn->json
              (:set xs)
                JsonValue :array $ map (.to-list xs) edn->json
              (:map entries)
                let
                    init $ assert-type ({}) (Map String JsonValue)
                  JsonValue :object $ foldl (to-pairs entries) init $ fn (acc pair)
                    let
                        k $ match (nth pair 0)
                          (:string s) s
                          (:tag t) t
                          (:symbol s) s
                          (:number n) (str n)
                          (:bool b) (if b |true |false)
                          _ |
                      .assoc acc k $ edn->json $ nth pair 1
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> JsonValue)
        'option-number->json $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn option-number->json (value)
            match value
              (:some n) (JsonValue :number n)
              (:none) (JsonValue :null)
          :examples $ []
          :schema $ quote $ Fn (Option Number) (-> JsonValue)
        'parse-schedule-document $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-schedule-document (text)
            match (try-parse-schedule-document text)
              (:ok document) document
              (:err msg) (raise msg)
          :examples $ []
          :schema $ quote $ Fn String (-> ScheduleDocument)
        'schedule->json $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn schedule->json (schedule)
            JsonValue :object $ ->
              assert-type ({}) (Map String JsonValue)
              .assoc |tasks $ task-map->json $ :tasks schedule
              .assoc |archives $ task-map->json $ :archives schedule
          :examples $ []
          :schema $ quote $ Fn Schedule (-> JsonValue)
        'storage-store->schedule $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn storage-store->schedule (stored)
            Schedule :tasks
              storage-task-map->task-map $ :tasks stored
              , :archives $ storage-task-map->task-map $ :archives stored
          :examples $ []
          :schema $ quote $ Fn storage/Store (-> Schedule)
        'storage-task->task $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn storage-task->task (task)
            Task :id (:id task) :text (:text task) :created-time (:created-time task) :done-time (:done-time task) :archived-time $ :archived-time task
          :examples $ []
          :schema $ quote $ Fn storage/Task (-> Task)
        'storage-task-map->task-map $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn storage-task-map->task-map (entries)
            let
                init $ assert-type ({}) (Map String Task)
              foldl (to-pairs entries) init $ fn (acc pair)
                .assoc acc (nth pair 0)
                  storage-task->task $ nth pair 1
          :examples $ []
          :schema $ quote $ Fn (Map String storage/Task)
            -> $ Map String Task
        'store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def store
            Store :states ({}) :router (Router :name :home) :content
              ScheduleDocument :schedule
                Schedule :tasks ({}) :archives $ {}
                , :original "|{}\n  :tasks $ {}\n  :archives $ {}"
              , :messages $ {}
          :examples $ []
          :schema $ quote Store
        'task->json $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn task->json (task)
            JsonValue :object $ ->
              assert-type ({}) (Map String JsonValue)
              .assoc |id $ JsonValue :string $ :id task
              .assoc |text $ JsonValue :string $ :text task
              .assoc |created-time $ JsonValue :number $ :created-time task
              .assoc |done-time $ option-number->json $ :done-time task
              .assoc |archived-time $ option-number->json $ :archived-time task
          :examples $ []
          :schema $ quote $ Fn Task (-> JsonValue)
        'task-map->json $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn task-map->json (tasks)
            let
                init $ assert-type ({}) (Map String JsonValue)
              JsonValue :object $ foldl (to-pairs tasks) init $ fn (acc pair)
                .assoc acc (nth pair 0)
                  task->json $ nth pair 1
          :examples $ []
          :schema $ quote $ Fn (Map String Task) (-> JsonValue)
        'try-decode-schedule $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-decode-schedule (edn)
            match edn
              (:map entries)
                let?
                    tasks $ match
                      get entries $ EdnValue :tag |tasks
                      (:some v) (try-decode-task-map-edn v)
                      (:none) (Result :err "|Missing :tasks")
                    archives $ match
                      get entries $ EdnValue :tag |archives
                      (:some v) (try-decode-task-map-edn v)
                      (:none) (Result :err "|Missing :archives")
                  Result :ok $ Schedule :tasks tasks :archives archives
              _ $ Result :err "|Expected a schedule map"
          :examples $ []
          :schema $ quote $ Fn EdnValue
            -> $ Result Schedule String
        'try-decode-task-edn $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-decode-task-edn (raw)
            match raw
              (:map entries)
                let?
                    id $ match
                      get entries $ EdnValue :tag |id
                      (:some v)
                        match v
                          (:string s) (Result :ok s)
                          _ $ Result :err "|Expected string :id"
                      (:none) (Result :err "|Missing :id")
                    text $ match
                      get entries $ EdnValue :tag |text
                      (:some v)
                        match v
                          (:string s) (Result :ok s)
                          _ $ Result :err "|Expected string :text"
                      (:none) (Result :err "|Missing :text")
                    created-time $ match
                      get entries $ EdnValue :tag |created-time
                      (:some v)
                        match v
                          (:number n) (Result :ok n)
                          _ $ Result :err "|Expected number :created-time"
                      (:none) (Result :err "|Missing :created-time")
                    done-time $ match
                      get entries $ EdnValue :tag |done-time
                      (:none) (Result :ok None)
                      (:some v)
                        match v
                          (:nil) (Result :ok None)
                          (:number n)
                            Result :ok $ Some n
                          _ $ Result :err "|Expected number or nil for :done-time"
                    archived-time $ match
                      get entries $ EdnValue :tag |archived-time
                      (:none) (Result :ok None)
                      (:some v)
                        match v
                          (:nil) (Result :ok None)
                          (:number n)
                            Result :ok $ Some n
                          _ $ Result :err "|Expected number or nil for :archived-time"
                  Result :ok $ Task :id id :text text :created-time created-time :done-time done-time :archived-time archived-time
              _ $ Result :err "|Expected a task map"
          :examples $ []
          :schema $ quote $ Fn EdnValue
            -> $ Result Task String
        'try-decode-task-map-edn $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-decode-task-map-edn (raw)
            match raw
              (:map entries)
                let
                    init $ assert-type
                      Result :ok $ assert-type ({}) (Map String Task)
                      Result (Map String Task) String
                  foldl (to-pairs entries) init $ fn (acc pair)
                    match acc
                      (:err msg) (Result :err msg)
                      (:ok m)
                        match (nth pair 0)
                          (:string task-id)
                            match
                              try-decode-task-edn $ nth pair 1
                              (:ok task)
                                Result :ok $ .assoc m task-id task
                              (:err msg) (Result :err msg)
                          _ $ Result :err "|Expected a string task key"
              _ $ Result :err "|Expected a task map"
          :examples $ []
          :schema $ quote $ Fn EdnValue
            -> $ Result (Map String Task) String
        'try-parse-schedule-document $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-parse-schedule-document (text)
            match (edn:parse text)
              (:ok parsed)
                match (try-decode-schedule parsed)
                  (:ok schedule)
                    Result :ok $ ScheduleDocument :schedule schedule :original text
                  (:err msg) (Result :err msg)
              (:err err-msg)
                match (try-parse-cirru-edn-as text storage/Store)
                  (:ok stored)
                    Result :ok $ ScheduleDocument :schedule (storage-store->schedule stored) :original text
                  (:err _)
                    match (try-parse-cirru-edn-as text Schedule)
                      (:ok schedule)
                        Result :ok $ ScheduleDocument :schedule schedule :original text
                      (:err _) (Result :err err-msg)
          :examples $ []
          :schema $ quote $ Fn String
            -> $ Result ScheduleDocument String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.schema
          :require $ app.storage :as storage
    'app.storage $ %{} 'FileEntry
      :defs $ {}
        'Store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Store
            :tasks $ Map String app.storage/Task
            :pointer Number
            :dragging-id String
            :dropping-id String
            :states $ Map respo.schema/CoordKey app.storage/StoredStateValue
            :archives $ Map String app.storage/Task
          :examples $ []
          :schema $ quote StructDef
        'StoredStateValue $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion StoredStateValue Bool Number String Tag Symbol (Option app.storage/StoredStateValue) (List app.storage/StoredStateValue) (Set app.storage/StoredStateValue) (Map app.storage/StoredStateValue app.storage/StoredStateValue)
          :examples $ []
          :schema $ quote UnionDef
        'Task $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Task (:id String) (:text String) (:done? Bool) (:sort-id String) (:created-time Number)
            :done-time $ Option Number
            :archived-time $ Option Number
          :examples $ []
          :schema $ quote StructDef
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.storage
          :require $ respo.schema :as respo.schema
    'app.style $ %{} 'FileEntry
      :defs $ {} $ 'css-title
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-title
            {} $ |$0 $ {} (:font-weight |100) (:font-family ui/font-fancy)
          :examples $ []
          :schema $ quote String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.style
          :require (respo-ui.core :as ui)
            respo.css :refer $ defstyle
    'app.updater $ %{} 'FileEntry
      :defs $ {}
        'update-draft-state $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn update-draft-state (states cursor data)
            match (.first cursor)
              (:none) (.assoc states :data data)
              (:some key)
                let
                    child $ match (.get states key)
                      (:some existing)
                        match existing
                          (Map m) m
                          _ $ assert-type ({}) (Map respo.schema/CoordKey app.schema/DraftStateValue)
                      (:none)
                        assert-type ({}) (Map respo.schema/CoordKey app.schema/DraftStateValue)
                  .assoc states key $ update-draft-state child (.rest cursor) data
          :examples $ []
          :schema $ quote $ Fn (Map respo.schema/CoordKey app.schema/DraftStateValue) (List respo.schema/CoordKey) app.schema/DraftStateValue
            -> $ Map respo.schema/CoordKey app.schema/DraftStateValue
        'updater $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:states cursor state)
                let
                    draft-map $ foldl (to-pairs state)
                      assert-type ({}) (Map respo.schema/CoordKey app.schema/DraftStateValue)
                      fn (acc pair)
                        .assoc acc (nth pair 0) (nth pair 1)
                  assoc store :states $ update-draft-state (:states store) cursor draft-map
              (:content content) (assoc store :content content)
              (:router router) (assoc store :router router)
              (:hydrate-storage data) data
          :examples $ []
          :schema $ quote $ Fn app.schema/Store app.schema/Op String Number (-> app.schema/Store)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater
