
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:description |) (:init-fn 'app.main/main!) (:mode :js) (:reload-fn 'app.main/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |respo.calcit/ |respo-ui.calcit/ |reel.calcit/ |js-ffi/
      :type-slots $ {} $ :dispatch-op 'app.schema/Op
  :files $ {}
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'comp-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (reel on-control!)
            let
                store $ :store reel
                states $ decode-map-as
                  .unwrap $ get store :states
                  Map respo.schema/CoordKey Dynamic
                router $ decode-map-as
                  .unwrap $ get store :router
                  Map Tag Dynamic
                route-name $ get router :name
                records $ app.schema/read-records $ .unwrap (get store :records)
              div
                {} $ :style $ .merge ui/global ui/fullscreen ui/column
                div
                  {} $ :style $ .merge ui/row-middle
                    {} $ :border-bottom $ str "|1px solid " (hsl 0 0 90)
                  render-entry |Home :home $ match route-name
                    (:some v) (identical? v :home)
                    (:none) false
                  render-entry |Editor :editor $ match route-name
                    (:some v) (identical? v :editor)
                    (:none) false
                match
                  match route-name
                    (:some value)
                      if
                        or (nil? value) (identical? false value)
                        , :home value
                    (:none) :home
                  :home $ comp-viewer (>> states :viewer) (record-values records)
                  :editor $ comp-editor (>> states :editor) records
                  :food-analysis $ comp-food-analysis (record-values records) (app.schema/read-year router)
                  :place-analysis $ comp-place-analysis (record-values records) (app.schema/read-year router)
                  _ $ comp-fallback $ match (get store :page)
                    (:some page)
                      if (nil? page) |Else $ str |Else page
                    (:none) |Else
                if dev?
                  Some $ comp-typed-reel (>> states :reel) reel ({}) on-control!
                  , None
                if dev?
                  Some $ comp-inspect |store store $ {} (:bottom 0)
                  , None
          :examples $ []
          :schema $ quote $ Fn
            reel.typed/State app.schema/Op $ Map Tag StoreValue
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> respo.schema/Component
            :generics StoreValue
            :features :js-ffi :state
            :open :decode
        'comp-fallback $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-fallback (text)
            div ({}) (<> text)
          :examples $ []
          :schema $ quote $ Fn String (-> respo.schema/Component)
        'record-values $ %{} 'CodeEntry
          :doc "|Project the stored records in their existing traversal order for views that do not use record IDs."
          :code $ quote $ defn record-values (records)
            map (map-entries records)
              fn (entry) entry.:value
          :examples $ []
          :schema $ quote $ Fn (Map K V)
            -> $ List V
            :generics K V
        'render-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-entry (title code active?)
            div
              {}
                :on-click $ fn (e d!)
                  hint-fn $ Fn respo.schema/RespoEvent
                    Fn app.schema/Op (-> Unit) (:features :io :state)
                    -> Unit
                    :features :io :state
                  d! $ app.schema/Op :navigate code None
                :style $ .merge
                  {} (:padding "|0 8px") (:margin "|0 8px") (:cursor :pointer)
                    :color $ hsl 0 0 70
                    :font-size 16
                    :font-family ui/font-fancy
                  if active?
                    {} $ :color $ hsl 0 0 30
                    {}
              <> title
          :examples $ []
          :schema $ quote $ Fn String Tag Bool (-> respo.schema/Element)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.container
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp >> <> div
            respo.comp.inspect :refer $ comp-inspect
            app.config :refer $ dev?
            app.comp.viewer :refer $ comp-viewer
            app.comp.editor :refer $ comp-editor
            app.comp.food-analysis :refer $ comp-food-analysis
            app.comp.place-analysis :refer $ comp-place-analysis
            reel.comp.reel :refer $ comp-typed-reel
    'app.comp.editor $ %{} 'FileEntry
      :defs $ {} $ 'comp-editor
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-editor (states records)
            let
                cursor $ match (get states :cursor)
                  (:some v)
                    decode-map-as v $ List respo.schema/CoordKey
                  (:none) ([])
                state $ match (get states :data)
                  (:some value)
                    match value
                      (Map m)
                        decode-map-as m $ Map Tag String
                      _ $ {} $ :text (format-cirru-edn records)
                  (:none)
                    {} $ :text $ format-cirru-edn records
              div
                {} $ :style $ .merge ui/expand
                  {} $ :padding 16
                textarea $ {}
                  :style $ .merge ui/textarea $ {} (:width |100%) (:height |80%) (:font-family ui/font-code) (:font-size 12) (:padding-bottom 200)
                  :value $ .unwrap $ get state :text
                  :placeholder "|EDN piece of diaries storage, keys are dates"
                  :on-input $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn app.schema/Op $ -> Unit
                      -> Unit
                    d! $ app.schema/Op :states cursor $ Some
                      assoc state :text $ decode-map-as (:value e) 'String
                    , &unit
                div
                  {} $ :style $ {} (:padding "|16px 0")
                  button $ {} (:style ui/button) (:inner-text |Analyze)
                    :on-click $ fn (e d!)
                      d! $ app.schema/Op :records $ app.schema/parse-records
                        .unwrap $ get state :text
                      d! $ app.schema/Op :states cursor None
                      d! $ app.schema/Op :navigate :home None
          :examples $ []
          :schema $ quote $ Fn respo.schema/States
            Map RecordKey $ Map Tag RecordValue
            -> respo.schema/Component
            :generics RecordKey RecordValue
            :open :decode
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.editor
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp div button textarea
    'app.comp.food-analysis $ %{} 'FileEntry
      :defs $ {} $ 'comp-food-analysis
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-food-analysis (records year)
            let
                foods $ -> records
                  filter $ fn (day-info)
                    match year
                      (:some selected) (matches-record-year? day-info selected)
                      (:none) true
                  map $ fn (x)
                    match (get x :food)
                      (:some value) (decode-map-as value String)
                      (:none) |
                  mapcat $ fn (chunk)
                    hint-fn $ Fn String $ -> (List String)
                    split-words ([]) | chunk
                  filter $ fn (x)
                    hint-fn $ Fn String $ -> Bool
                    not $ .blank? x
                  frequencies
              div
                {} $ :style $ .merge ui/expand ui/column
                  {} $ :padding "|8px 16px"
                div
                  {} $ :style $ {}
                  <>
                    str "|Foods of " $ match year
                      (:some selected) (str selected)
                      (:none) |all
                    {} $ :font-family ui/font-fancy
                keyed->
                  {} $ :style $ .merge ui/expand
                    {} $ :column-count 10
                  -> (map-entries foods)
                    .sort-by $ fn (entry) negate entry.:value
                    map $ fn (entry)
                      keyed-element entry.:key $ div
                        {} $ :style $ {} (:padding "|0 8px") (:line-height 1.5)
                        <> (str entry.:value)
                          {} (:margin-right 8) (:font-family ui/font-code) (:font-size 10)
                            :color $ hsl 0 0 70
                        <> entry.:key $ {} (:font-size 12) (:white-space :nowrap)
          :examples $ []
          :schema $ quote $ Fn
            List $ Map Tag V
            Option Number
            -> respo.schema/Component
            :generics V
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.food-analysis
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp keyed-> keyed-element <> div
            app.util.string :refer $ split-words
            app.util :refer $ matches-record-year?
    'app.comp.place-analysis $ %{} 'FileEntry
      :defs $ {} $ 'comp-place-analysis
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-place-analysis (records year)
            let
                records $ -> records
                  filter $ fn (day-info)
                    match year
                      (:some selected) (matches-record-year? day-info selected)
                      (:none) true
                  map $ fn (x)
                    match (get x :place)
                      (:some value) (decode-map-as value String)
                      (:none) |
                  mapcat $ fn (chunk)
                    hint-fn $ Fn String $ -> (List String)
                    split-words-comma ([]) | chunk
                  filter $ fn (x)
                    hint-fn $ Fn String $ -> Bool
                    not $ .blank? x
                  frequencies
              div
                {} $ :style $ .merge ui/expand ui/column
                  {} $ :padding "|8px 16px"
                div
                  {} $ :style $ {}
                  <>
                    str "|Places of " $ match year
                      (:some selected) (str selected)
                      (:none) |all
                    {} $ :font-family ui/font-fancy
                keyed->
                  {} $ :style $ .merge ui/expand
                    {} $ :column-count 6
                  -> (map-entries records)
                    .sort-by $ fn (entry) negate entry.:value
                    map $ fn (entry)
                      keyed-element entry.:key $ div
                        {} $ :style $ {} (:padding "|0 8px") (:line-height 1.5)
                        <> (str entry.:value)
                          {} (:margin-right 8) (:font-family ui/font-code) (:font-size 10)
                            :color $ hsl 0 0 70
                        <> entry.:key $ {} (:font-size 12) (:white-space :nowrap)
          :examples $ []
          :schema $ quote $ Fn
            List $ Map Tag V
            Option Number
            -> respo.schema/Component
            :generics V
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.place-analysis
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp keyed-> keyed-element <> div
            app.util.string :refer $ split-words-comma
            app.util :refer $ matches-record-year?
    'app.comp.viewer $ %{} 'FileEntry
      :defs $ {}
        'DayEntry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct DayEntry (:date String) (:text String)
          :examples $ []
          :schema $ quote StructDef
        'WeekGroup $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct WeekGroup (:week String)
            :days $ List app.comp.viewer/DayEntry
          :examples $ []
          :schema $ quote StructDef
        'comp-filter-buttons $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-filter-buttons (new-page)
            div
              {} $ :style ui/row-middle
              a $ {} (:style ui/link) (:inner-text |Group)
                :on-click $ fn (e d!)
                  hint-fn $ Fn respo.schema/RespoEvent
                    Fn app.schema/Op (-> Unit) (:features :io :state)
                    -> Unit
                    :features :io :state
                  d! $ app.schema/Op :navigate new-page None
              a $ {} (:style ui/link) (:inner-text "|Group 2021")
                :on-click $ fn (e d!)
                  hint-fn $ Fn respo.schema/RespoEvent
                    Fn app.schema/Op (-> Unit) (:features :io :state)
                    -> Unit
                    :features :io :state
                  d! $ app.schema/Op :navigate new-page $ Some 2021
              a $ {} (:style ui/link) (:inner-text "|Group 2020")
                :on-click $ fn (e d!)
                  hint-fn $ Fn respo.schema/RespoEvent
                    Fn app.schema/Op (-> Unit) (:features :io :state)
                    -> Unit
                    :features :io :state
                  d! $ app.schema/Op :navigate new-page $ Some 2020
              a $ {} (:style ui/link) (:inner-text "|Group 2019")
                :on-click $ fn (e d!)
                  hint-fn $ Fn respo.schema/RespoEvent
                    Fn app.schema/Op (-> Unit) (:features :io :state)
                    -> Unit
                    :features :io :state
                  d! $ app.schema/Op :navigate new-page $ Some 2019
              a $ {} (:style ui/link) (:inner-text "|Group 2018")
                :on-click $ fn (e d!)
                  hint-fn $ Fn respo.schema/RespoEvent
                    Fn app.schema/Op (-> Unit) (:features :io :state)
                    -> Unit
                    :features :io :state
                  d! $ app.schema/Op :navigate new-page $ Some 2018
          :examples $ []
          :schema $ quote $ Fn Tag (-> respo.schema/Component)
        'comp-viewer $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-viewer (states records)
            let
                cursor $ match (get states :cursor)
                  (:some v)
                    decode-map-as v $ List respo.schema/CoordKey
                  (:none) ([])
                state $ match (get states :data)
                  (:some value)
                    match value
                      (Map m)
                        decode-map-as m $ Map Tag Tag
                      _ $ {} $ :tag :food
                  (:none)
                    {} $ :tag :food
                selected-tag $ .unwrap $ get state :tag
              div
                {} $ :style $ .merge ui/expand ui/column
                  {} $ :padding 16
                div
                  {} $ :style $ .merge ui/row-parted
                    {} $ :padding-bottom 12
                  div
                    {} $ :style ui/row-middle
                    <> |Filters
                    space-x 16
                    keyed->
                      {} $ :style ui/row-middle
                      -> tags $ map $ fn (tag)
                        keyed-element tag $ span $ {}
                          :style $ .merge style-tag $ if (= tag selected-tag)
                            {} $ :background-color $ hsl 200 80 70
                            {}
                          :inner-text tag
                          :on-click $ fn (e d!)
                            d! $ app.schema/Op :states cursor $ Some (assoc state :tag tag)
                  match selected-tag
                    :food $ Some $ comp-filter-buttons :food-analysis
                    :place $ Some $ comp-filter-buttons :place-analysis
                    _ None
                keyed->
                  {} $ :style $ .merge ui/expand
                    {} $ :border-top $ str "|1px solid " (hsl 0 0 80)
                  -> records
                    .foldl ([])
                      fn (days info)
                        hint-fn $ Fn (List DayEntry) (Map Tag RecordValue)
                          -> $ List DayEntry
                        match (get info selected-tag)
                          (:some content)
                            if (non-nil? content)
                              conj days $ DayEntry :date
                                decode-map-as
                                  .unwrap $ get info :date
                                  , 'String
                                , :text $ str content
                              , days
                          (:none) days
                    group-by $ fn (day)
                      hint-fn $ Fn DayEntry $ -> String
                      week-key $ :date day
                    map-list-kv $ fn (week days) (WeekGroup :week week :days days)
                    .sort $ fn (a b)
                      hint-fn $ Fn WeekGroup WeekGroup $ -> Number
                      &compare (:week a) (:week b)
                    .map $ fn (group)
                      let
                          days-info $ .sort-by (:days group)
                            fn (day)
                              hint-fn $ Fn DayEntry $ -> String
                              :date day
                        keyed-element (:week group)
                          div
                            {} $ :style $ {} (:padding-top 8)
                            div $ {}
                              :style $ {} $ :font-family ui/font-fancy
                              :inner-text $ :date $ .unwrap (first days-info)
                            keyed->
                              {} $ :style $ .merge ui/row ({})
                              map days-info $ fn (day)
                                hint-fn $ Fn DayEntry $ -> respo.schema/ChildPair
                                keyed-element (:date day)
                                  div
                                    {} $ :style $ .merge ui/expand
                                      {}
                                        :border-left $ str "|1px solid " $ hsl 0 0 80
                                        :padding |8px
                                    <>
                                      weekday $ :date day
                                      {}
                                        :color $ hsl 0 0 80
                                        :margin 8
                                        :font-size 12
                                        :font-family ui/font-fancy
                                    <> $ :text day
          :examples $ []
          :schema $ quote $ Fn respo.schema/States
            List $ Map Tag RecordValue
            -> respo.schema/Component
            :generics RecordValue
            :open :decode
        'style-tag $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-tag
            decode-map-as
              {}
                :background-color $ hsl 200 80 85
                :padding "|0 8px"
                :margin "|0 8px"
                :border-radius |4px
                :color :white
                :cursor :pointer
              Map Tag respo-ui.schema/StyleValue
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'tags $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def tags ([] :food :mood :place :met :highlight :exercise)
          :examples $ []
          :schema $ quote $ List Tag
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.viewer
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp >> keyed-> keyed-element <> div span a
            respo.comp.space :refer $ space-x
            app.js-adapter :refer $ week-key weekday
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'dev? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def dev?
            = |dev $
              get-env |mode
              , .unwrap-or |release
          :examples $ []
          :schema $ quote Bool
        'site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def site
            {} (:dev-ui |http://localhost:8100/main-fonts.css) (:release-ui |http://cdn.tiye.me/favored-fonts/main-fonts.css) (:cdn-url |https://cos-sh.tiye.me/Memkits/diary-viewer/) (:title "|Diary Viewer") (:icon |http://cdn.tiye.me/logo/memkits.png) (:storage-key |diary-viewer)
          :examples $ []
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.config
    'app.js-adapter $ %{} 'FileEntry
      :defs $ {}
        'DateYearHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait DateYearHost
            .get-full-year $ Fn app.js-adapter/DateYearHost $ -> Number
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'trim-left $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn trim-left (text)
            js-ffi.contract/expect-string |trimLeft $ .!trimLeft text
          :examples $ []
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
        'week-key $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn week-key (date) (raise "|JavaScript host required")
          :examples $ []
          :ffi $ {} (:target :browser)
            :js $ {}
              :inline "|(date) => { const time = luxon.DateTime.fromISO(date); return String(time.year) + '-' + String(Math.floor(time.ordinal / 7)).padStart(2, '0'); }"
              :modules $ {} $ :luxon |luxon
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
        'weekday $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn weekday (date) (raise "|JavaScript host required")
          :examples $ []
          :ffi $ {} (:target :browser)
            :js $ {}
              :inline "|(date) => luxon.DateTime.fromISO(date).toFormat('EEE')"
              :modules $ {} $ :luxon |luxon
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.js-adapter
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*mounted? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *mounted? false
          :examples $ []
          :schema $ quote $ Ref Bool
        '*reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reel (typed/new-reel schema/store)
          :examples $ []
          :schema $ quote $ Ref
            typed/State schema/Op $ Map Tag respo.schema/StateValue
        'dispatch-resolved! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch-resolved! (op)
            hint-fn $ Fn schema/ResolvedOp (-> Unit) (:features :js-ffi)
            reset! *reel $ match op
              (reel.typed/Control control) (typed/apply-control updater @*reel control)
              (app.schema/Op action)
                typed/record-op updater @*reel action (generate-id!) (host/now-ms)
            when @*mounted? $ render-app!
            , &unit
          :examples $ []
          :schema $ quote $ Fn schema/ResolvedOp (-> Unit) (:features :io :js-ffi :state)
        'load-records! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn load-records! (source)
            dispatch-resolved! $ app.schema/Op :records $ schema/parse-json-records source
          :examples $ []
          :schema $ quote $ Fn String (-> Unit) (:features :io :state)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            reset! *mounted? true
            render-app!
            listen-devtools-toggle! |k $ fn () $ on-control! (reel.typed/Control :toggle)
            println "|App started."
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'mount-target $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def mount-target
            .unwrap $ respo.ffi.browser/query-selector |.app
          :examples $ []
          :schema $ quote respo.dom/DomElement
        'on-control! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-control! (control) (dispatch-resolved! control)
          :examples $ []
          :schema $ quote $ Fn typed/Control (-> Unit) (:features :io :state)
        'persist-storage! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn persist-storage! ()
            browser/storage-set!
                get config/site :storage-key
                , .unwrap
              format-cirru-edn $ :store @*reel
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! () (clear-cache!)
            reset! *reel $ typed/refresh updater @*reel schema/store
            reset! *mounted? true
            render-app!
            println |Code-updated.
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            render-with! mount-target
              fn () $ comp-container @*reel on-control!
              fn (op)
                hint-fn $ Fn schema/Op $ -> Unit
                when config/dev? $ println |Dispatch: op
                dispatch-resolved! op
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'repeat! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn repeat! (duration cb)
            browser/set-timeout!
              fn () (cb) (repeat! duration cb)
              * 1000 duration
            , &unit
          :examples $ []
          :schema $ quote $ Fn Number
            Fn $ -> Unit
            -> Unit
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.main
          :require
            respo.core :refer $ render-with! clear-cache!
            app.comp.container :refer $ comp-container
            app.updater :refer $ updater
            app.schema :as schema
            reel.util :refer $ listen-devtools-toggle!
            app.config :as config
            js-ffi.browser :as browser
            reel.typed :as typed
            js-ffi.shared :as host
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'Op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum Op
            :states (List respo.schema/CoordKey)
              Option $ Map Tag respo.schema/StateValue
            :records $ Map respo.schema/StateValue $ Map Tag respo.schema/StateValue
            :navigate Tag $ Option Number
            :hydrate-storage $ Map Tag respo.schema/StateValue
          :examples $ []
          :schema $ quote EnumDef
        'ResolvedOp $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion ResolvedOp Op reel.typed/Control
          :examples $ []
          :schema $ quote UnionDef
        'edn->state-value $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn->state-value (v)
            match v
              (:nil) None
              (:bool b) b
              (:number n) n
              (:string s) s
              (:tag s) (to-tag s)
              (:symbol s) s
              (:list xs) (map xs edn->state-value)
              (:set xs) (map xs edn->state-value)
              (:map m)
                foldl (.to-list m) ({})
                  fn (acc pair)
                    let
                        k $ edn->state-value $ .unwrap (get pair 0)
                        val $ edn->state-value $ .unwrap (get pair 1)
                      assoc acc k val
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> respo.schema/StateValue)
        'json->state-value $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn json->state-value (v)
            match v
              (:null) None
              (:bool b) b
              (:number n) n
              (:string s) s
              (:array xs) (map xs json->state-value)
              (:object m)
                foldl
                  .to-list $ keys m
                  assert-type ({}) (Map Tag respo.schema/StateValue)
                  fn (acc k)
                    assoc acc (to-tag k)
                      json->state-value $ .unwrap $ &map:get m k
          :examples $ []
          :schema $ quote $ Fn JsonValue (-> respo.schema/StateValue)
        'parse-json-records $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-json-records (source)
            match (json:parse source)
              (:ok jv)
                match jv
                  (:object m)
                    foldl
                      .to-list $ keys m
                      assert-type ({})
                        Map respo.schema/StateValue $ Map Tag respo.schema/StateValue
                      fn (acc k)
                        let
                            rec-jv $ .unwrap $ &map:get m k
                          match rec-jv
                            (:object rm)
                              let
                                  rec $ foldl
                                    .to-list $ keys rm
                                    assert-type ({}) (Map Tag respo.schema/StateValue)
                                    fn (racc rk)
                                      assoc racc (to-tag rk)
                                        json->state-value $ .unwrap $ &map:get rm rk
                                assoc acc k rec
                            _ $ raise |Expected-record-object
                  _ $ raise |Expected-records-object
              (:err msg) (raise msg)
          :examples $ []
          :schema $ quote $ Fn String
            -> $ Map respo.schema/StateValue $ Map Tag respo.schema/StateValue
        'parse-records $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-records (raw)
            match (edn:parse raw)
              (:ok edn)
                read-records $ edn->state-value edn
              (:err msg) (raise msg)
          :examples $ []
          :schema $ quote $ Fn String
            -> $ Map respo.schema/StateValue $ Map Tag respo.schema/StateValue
            :open :decode
        'read-records $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-records (value)
            let
                raw $ decode-map-as value $ Map Dynamic Dynamic
              foldl
                .to-list $ keys raw
                assert-type ({})
                  Map respo.schema/StateValue $ Map Tag respo.schema/StateValue
                fn (acc k)
                  let
                      rec-raw $ decode-map-as
                        .unwrap $ &map:get raw k
                        Map Tag Dynamic
                      rec $ foldl
                        .to-list $ keys rec-raw
                        assert-type ({}) (Map Tag respo.schema/StateValue)
                        fn (racc rk)
                          assoc racc rk $ respo.schema/state-value $ .unwrap (&map:get rec-raw rk)
                    assoc acc (respo.schema/state-value k) rec
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Map respo.schema/StateValue $ Map Tag respo.schema/StateValue
            :generics Input
            :open :decode
        'read-year $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-year (router)
            match (get router :data)
              (:some value)
                if (non-nil? value)
                  Some $ decode-map-as value 'Number
                  , None
              (:none) None
          :examples $ []
          :schema $ quote $ Fn (Map Tag V)
            -> $ Option Number
            :generics V
            :open :decode
        'store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def store
            {}
              :states $ {}
              :records $ {}
              :router $ {} (:name :home) (:data None)
          :examples $ []
          :schema $ quote $ Map Tag respo.schema/StateValue
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.schema
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:states cursor s)
                match s
                  (:some state) (update-states store cursor state)
                  (:none) (update-states store cursor nil)
              (:records op-data)
                assoc store :records $ respo.schema/state-value op-data
              (:navigate name year)
                assoc store :router $ match year
                  (:some selected)
                    respo.schema/state-value $ {} (:name name) (:data selected)
                  (:none)
                    respo.schema/state-value $ {} $ :name name
              (:hydrate-storage op-data) op-data
          :examples $ []
          :schema $ quote $ Fn (Map Tag respo.schema/StateValue) app.schema/Op String Number
            -> $ Map Tag respo.schema/StateValue
            :features :js-ffi
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater
          :require $ respo.cursor :refer $ update-states
    'app.util $ %{} 'FileEntry
      :defs $ {}
        'RecordTime $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion RecordTime Number String Bool
          :examples $ []
          :schema $ quote UnionDef
        'get-year $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn get-year (x)
            let
                d $ js-cast (calcit.js/new js/Date x) 'app.js-adapter/DateYearHost
              d .get-full-year
          :examples $ []
          :schema $ quote $ Fn RecordTime (-> Number) (:features :js-ffi)
        'matches-record-year? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn matches-record-year? (record year)
            match (get record :time)
              (:some raw)
                if (nil? raw)
                  = year $ get-year 0
                  match (try-decode-map-as raw RecordTime)
                    (:ok time)
                      = year $ get-year time
                    (:err _) false
              (:none)
                = year $ get-year 0
          :examples $ []
          :schema $ quote $ Fn (Map Tag Value) Number (-> Bool) (:generics Value) (:features :js-ffi) (:open :decode)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.util
          :require $ app.js-adapter :refer $ DateYearHost
    'app.util.string $ %{} 'FileEntry
      :defs $ {}
        'split-words $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn split-words (acc buffer text)
            if (.blank? text)
              if (.blank? buffer) acc $ conj acc buffer
              let
                  cursor $
                    first text
                    , .unwrap
                match cursor
                  "| " $ recur
                    if (.blank? buffer) acc $ conj acc buffer
                    , | $ .slice text 1
                  |, $ recur
                    if (.blank? buffer) acc $ conj acc buffer
                    , | $ .slice text 1
                  _ $ recur acc (str buffer cursor) (.slice text 1)
          :examples $ []
          :schema $ quote $ Fn (List String) String String
            -> $ List String
        'split-words-comma $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn split-words-comma (acc buffer text)
            if (.blank? text)
              if (.blank? buffer) acc $ conj acc buffer
              let
                  cursor $
                    first text
                    , .unwrap
                match cursor
                  |, $ recur
                    if (.blank? buffer) acc $ conj acc buffer
                    , | $ trim-left (.slice text 1)
                  _ $ recur acc (str buffer cursor) (.slice text 1)
          :examples $ []
          :schema $ quote $ Fn (List String) String String
            -> $ List String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.util.string
          :require $ app.js-adapter :refer $ trim-left
