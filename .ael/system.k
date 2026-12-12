import ael
import ael.impl
import ael.ref

# Ownership-only draft (step 3 of the onboarding loop).
# Dart sources are not indexed by this AEL version, so Dart
# components deliberately carry no `owns` glob (that would fail
# bind/broken-anchor); each is anchored with impl.file instead.
# Dataset processing is external (~/Kutai2Indo, HF ikyyyimut/kamus-kutai);
# this repo only consumes finished Parquet snapshots in assets/data/.

ael.Component("app_shell") {
    title = "App shell"
    statement = "App entrypoint, MaterialApp bootstrap and bottom-navigation shell."
    uses = [
        ael.Use(ref.component("app_state")) { purpose = "Hosts the single KamusState instance provided to all screens." }
        ael.Use(ref.component("features")) { purpose = "Composes feature screens into the bottom-navigation shell." }
        ael.Use(ref.component("shared_ui")) { purpose = "Applies the shared app theme and responsive content width." }
    ]
}

ael.Component("dictionary_data") {
    title = "Dictionary data"
    statement = "Bundled and user-supplied Parquet dictionary data: tolerant parsing, search indexes and in-memory projections."
    forbids = [
        ael.Forbid(ref.component("features")) { reason = "Parquet parsing and data models never depend on screen widgets." }
        ael.Forbid(ref.component("app_state")) { reason = "Dictionary data is a leaf below app state; KamusState calls down into it, never the reverse." }
    ]
    preserves = [ref.invariant("index_entry_alignment")]
}

ael.Component("preferences") {
    title = "Preferences"
    statement = "Local SharedPreferences persistence for settings, favorites, history, suggestions and custom Parquet bytes."
    forbids = [
        ael.Forbid(ref.component("dictionary_data")) { reason = "Preferences stores opaque Base64 bytes and settings; it never parses Parquet content." }
        ael.Forbid(ref.component("features")) { reason = "Persistence leaf never depends on feature screens." }
    ]
}

ael.Component("app_state") {
    title = "App state"
    statement = "Single KamusState ChangeNotifier coordinating dictionary data, preferences and all screen reads."
    uses = [
        ael.Use(ref.component("dictionary_data")) { purpose = "Loads and parses bundled or custom Parquet bytes and applies search indexes." }
        ael.Use(ref.component("preferences")) { purpose = "Reads and writes favorites, history, suggestions, settings and custom Parquet bytes." }
    ]
    forbids = [
        ael.Forbid(ref.component("features")) { reason = "State depends on data models, never on screen widgets; features read state, not vice versa." }
    ]
    preserves = [ref.invariant("hotswap_atomicity"), ref.invariant("index_entry_alignment")]
}

ael.Component("features") {
    title = "Feature screens"
    statement = "Home, dictionary, category, favorites, history, study and about/settings screens."
    uses = [
        ael.Use(ref.component("app_state")) { purpose = "Reads entries, favorites, history and settings; triggers navigation and data actions without owning persistence." }
        ael.Use(ref.component("shared_ui")) { purpose = "Shared theme tokens, responsive wrappers and common widgets." }
        ael.Use(ref.component("dictionary_data")) { purpose = "Consumes DictionaryEntry and CategoryItem value types for display." }
    ]
    forbids = [
        ael.Forbid(ref.component("content_pipeline")) { reason = "Shipped screens never import offline PDF/JSON conversion tools; content lands only as bundled Parquet assets." }
        ael.Forbid(ref.component("android_platform")) { reason = "Feature screens never depend on Android signing or runner scaffolding." }
    ]
}

ael.Component("shared_ui") {
    title = "Shared UI"
    statement = "Theme, responsive layout helpers and common widgets shared by feature screens."
    uses = [
        ael.Use(ref.component("app_state")) { purpose = "Common widgets read display settings from KamusState." }
    ]
    forbids = [
        ael.Forbid(ref.component("dictionary_data")) { reason = "Shared widgets render values; they never parse Parquet or touch storage." }
    ]
}

ael.Component("content_pipeline") {
    title = "Content pipeline"
    statement = "EXTERNAL workspace (~/Kutai2Indo + Hugging Face ikyyyimut/kamus-kutai): all PDF/JSON dataset processing lives there and publishes finished Parquet snapshots. This repo only takes the finished snapshot into assets/data/."
    rationale = "KK is dictionary-only: it consumes finished Parquet (bundled assets + user hotswap of a finished .parquet + runtime download of the published snapshot from HF ikyyyimut/kamus-kutai, fetched only on explicit user action) and hosts no dataset processing. Processing code formerly under tool/** moves to ~/Kutai2Indo; no new processing code lands here."
    forbids = [
        ael.Forbid(ref.component("app_state")) { reason = "Offline dataset processing in ~/Kutai2Indo writes dataset files only; it never imports or mutates live app state." }
    ]
}

ael.Component("android_platform") {
    title = "Android platform"
    statement = "Android runner scaffolding and release signing configuration."
    forbids = [
        ael.Forbid(ref.component("features")) { reason = "Signing configuration never depends on feature screens." }
    ]
}

impl.Bind(ref.component("app_shell")) {
    code = [
        impl.file("lib/main.dart"),
        impl.file("lib/app/kamus_app.dart"),
        impl.file("lib/app/main_shell.dart"),
    ]
}

impl.Bind(ref.component("dictionary_data")) {
    code = [
        impl.file("lib/data/models/dictionary_entry.dart"),
        impl.file("lib/data/models/category_item.dart"),
        impl.file("lib/data/models/word_suggestion.dart"),
        impl.file("lib/data/services/dictionary_repository.dart"),
    ]
}

impl.Bind(ref.component("preferences")) {
    code = [impl.file("lib/data/services/preferences_service.dart")]
}

impl.Bind(ref.component("app_state")) {
    code = [impl.file("lib/state/kamus_state.dart")]
}

impl.Bind(ref.component("features")) {
    code = [
        impl.file("lib/features/home/home_screen.dart"),
        impl.file("lib/features/dictionary/dictionary_screen.dart"),
        impl.file("lib/features/dictionary/detail_screen.dart"),
        impl.file("lib/features/category/category_screen.dart"),
        impl.file("lib/features/favorites/favorites_screen.dart"),
        impl.file("lib/features/history/history_screen.dart"),
        impl.file("lib/features/study/study_screen.dart"),
        impl.file("lib/features/about/about_screen.dart"),
    ]
}

impl.Bind(ref.component("shared_ui")) {
    code = [
        impl.file("lib/core/theme/app_theme.dart"),
        impl.file("lib/core/widgets/common_widgets.dart"),
        impl.file("lib/core/utils/category_icon.dart"),
    ]
}

# External by design: no owns glob — the processing tools live in
# ~/Kutai2Indo, NOT in this repo. KK only takes finished snapshots
# into assets/data/. The component records the boundary; the
# dataset snapshot itself originates from HF ikyyyimut/kamus-kutai.
impl.Bind(ref.component("content_pipeline")) {
    code = [impl.file("assets/data/kosakata_lengkap.parquet")]
}


impl.Bind(ref.component("android_platform")) {
    code = [impl.file("android/app/build.gradle.kts")]
}

# --- Deepening: DictionaryRepository parse seam (R4: bundled parquet is the shipped dataset) ---

ael.Interface("parquet_dictionary_format") {
    mechanism = "format"
    title = "Parquet dictionary format"
    statement = "Bundled kamus_lengkap.parquet and kategori.parquet files parse tolerantly, with required columns enforced and optional columns defaulting."
    compatibility = "column additions are backward-compatible; missing required columns fail with FormatException"
}

ael.State(ref.component("dictionary_data"), "bundled_parquet") {
    form = "store"
    persistence = "disk"
    access = "owner_only"
    concurrency = "immutable"
    title = "Bundled Parquet"
    statement = "Immutable bundled parquet assets shipped in assets/data/."
}

ael.State(ref.component("dictionary_data"), "parsed_indexes") {
    form = "cache"
    persistence = "memory"
    access = "owner_only"
    concurrency = "single_owner"
    invalidation = "Rebuilt whenever KamusState applies new parsed words."
    title = "Parsed indexes"
    statement = "In-memory search haystacks, lowercased fields and derived indexes built during parse."
    derived_from = ref.component("dictionary_data").state("bundled_parquet")
}

ael.Operation(ref.component("dictionary_data"), "parse_words") {
    interface = ref.interface("parquet_dictionary_format")
    title = "Parse words parquet"
    statement = "Parses words parquet bytes into sorted entries plus search indexes, tolerating missing optional columns."
    reads = [ref.component("dictionary_data").state("bundled_parquet")]
    writes = [ref.component("dictionary_data").state("parsed_indexes")]
    errors = {
        FormatException = "Missing required column or empty table; aborts parse without partial indexes."
    }
}

ael.Operation(ref.component("dictionary_data"), "parse_categories") {
    interface = ref.interface("parquet_dictionary_format")
    title = "Parse categories parquet"
    statement = "Parses categories parquet bytes into category items keyed by id."
    reads = [ref.component("dictionary_data").state("bundled_parquet")]
    errors = {
        FormatException = "Missing required column or empty table; aborts parse."
    }
}

ael.Invariant("hotswap_atomicity") {
    category = "consistency"
    title = "Hotswap is atomic"
    statement = "A failed custom-Parquet hotswap leaves the active entries, indexes and persisted custom bytes unchanged."
    scope = [ref.component("app_state")]
}

ael.Invariant("index_entry_alignment") {
    category = "consistency"
    title = "Indexes stay aligned with entries"
    statement = "Every derived index list has the same length and order as entries after any load or hotswap."
    scope = [ref.component("dictionary_data"), ref.component("app_state")]
}

ael.Operation(ref.component("app_state"), "load") {
    title = "Load state"
    statement = "Loads preferences, then bundled or persisted custom Parquet, falling back to bundled data on parse failure."
    calls = [ref.component("dictionary_data").operation("load_dictionary")]
    writes = [ref.component("app_state").state("active_dictionary")]
    errors = {
        StateError = "Concurrent data operation in progress; caller must wait."
    }
    preserves = [ref.invariant("hotswap_atomicity"), ref.invariant("index_entry_alignment")]
}

ael.State(ref.component("app_state"), "active_dictionary") {
    form = "cache"
    persistence = "memory"
    access = "owner_only"
    concurrency = "single_owner"
    invalidation = "Replaced atomically by load, hotswap and reset-to-bundled."
    title = "Active dictionary"
    statement = "Currently active entries, categories and derived search indexes held by KamusState."
    derived_from = ref.component("dictionary_data").state("parsed_indexes")
    preserves = [ref.invariant("index_entry_alignment")]
}

ael.State(ref.component("preferences"), "local_preferences") {
    form = "store"
    persistence = "disk"
    access = "owner_only"
    concurrency = "single_owner"
    title = "Local preferences"
    statement = "SharedPreferences-backed local store for settings, favorites, history, suggestions and custom Parquet bytes."
}

ael.Operation(ref.component("dictionary_data"), "load_dictionary") {
    title = "Load dictionary"
    statement = "Loads bundled or caller-supplied custom Parquet bytes and parses them into entries, categories and indexes."
    reads = [ref.component("dictionary_data").state("bundled_parquet")]
    writes = [ref.component("dictionary_data").state("parsed_indexes")]
}

ael.Operation(ref.component("preferences"), "persist_custom_parquet") {
    title = "Persist custom Parquet"
    statement = "Stores custom words or categories Parquet bytes Base64-encoded in SharedPreferences."
    writes = [ref.component("preferences").state("local_preferences")]
    errors = {
        StateError = "Local storage full; bytes were not persisted."
    }
    preserves = [ref.invariant("hotswap_atomicity")]
}

ael.Operation(ref.component("preferences"), "clear_custom_parquet") {
    title = "Clear custom Parquet"
    statement = "Removes persisted custom Parquet bytes and names from SharedPreferences."
    writes = [ref.component("preferences").state("local_preferences")]
}

ael.Operation(ref.component("app_state"), "hotswap_words") {
    title = "Hotswap words"
    statement = "Parses and persists replacement words Parquet, then swaps the active dictionary atomically."
    calls = [
        ref.component("dictionary_data").operation("parse_words"),
        ref.component("preferences").operation("persist_custom_parquet"),
    ]
    writes = [ref.component("app_state").state("active_dictionary")]
    errors = {
        FormatException = "Replacement bytes are not valid words Parquet; active dictionary and persisted bytes unchanged."
        StateError = "Concurrent data operation in progress, or local storage full; active dictionary unchanged."
    }
    preserves = [ref.invariant("hotswap_atomicity"), ref.invariant("index_entry_alignment")]
}

ael.Operation(ref.component("dictionary_data"), "fetch_hf_snapshot") {
    interface = ref.interface("parquet_dictionary_format")
    title = "Fetch Hugging Face snapshot"
    statement = "Downloads the finished words and categories Parquet snapshot from HF ikyyyimut/kamus-kutai, but only on explicit user action; nothing is fetched automatically."
    effects = ["io"]
    errors = {
        NetworkException = "Download failed or timed out; the caller keeps the active dictionary unchanged."
        FormatException = "Downloaded bytes are not valid snapshot Parquet; the caller keeps the active dictionary unchanged."
    }
}

ael.Operation(ref.component("app_state"), "update_from_huggingface") {
    title = "Update dataset from Hugging Face"
    statement = "Fetches the published snapshot, parses it before persisting, then swaps the active dictionary atomically using the same hotswap path as a user-picked file."
    calls = [
        ref.component("dictionary_data").operation("fetch_hf_snapshot"),
        ref.component("dictionary_data").operation("parse_words"),
        ref.component("dictionary_data").operation("parse_categories"),
        ref.component("preferences").operation("persist_custom_parquet"),
    ]
    writes = [ref.component("app_state").state("active_dictionary")]
    errors = {
        NetworkException = "Snapshot download failed; active dictionary and persisted bytes unchanged."
        FormatException = "Replacement bytes are not valid snapshot Parquet; active dictionary and persisted bytes unchanged."
        StateError = "Concurrent data operation in progress, or local storage full; active dictionary unchanged."
    }
    preserves = [ref.invariant("hotswap_atomicity"), ref.invariant("index_entry_alignment")]
}

ael.Operation(ref.component("app_state"), "reset_bundled") {
    title = "Reset to bundled"
    statement = "Clears persisted custom Parquet and reloads the bundled datasets."
    calls = [
        ref.component("preferences").operation("clear_custom_parquet"),
        ref.component("dictionary_data").operation("load_dictionary"),
    ]
    writes = [ref.component("app_state").state("active_dictionary")]
    preserves = [ref.invariant("index_entry_alignment")]
}

# --- Verified-by bindings (smallest existing guards) ---

impl.Bind(ref.invariant("index_entry_alignment")) {
    verified_by = [impl.file("test/dictionary_entry_test.dart")]
}

impl.Bind(ref.invariant("hotswap_atomicity")) {
    verified_by = [impl.file("test/dictionary_entry_test.dart"), impl.file("test/dataset_update_test.dart")]
}

impl.Bind(ref.component("dictionary_data").operation("parse_words")) {
    verified_by = [impl.file("test/dictionary_entry_test.dart")]
}

impl.Bind(ref.component("dictionary_data").operation("parse_categories")) {
    verified_by = [impl.file("test/dictionary_entry_test.dart")]
}

impl.Bind(ref.component("app_state").operation("hotswap_words")) {
    verified_by = [impl.file("test/dictionary_entry_test.dart")]
}

impl.Bind(ref.component("dictionary_data").operation("parse_words")) {
    code = [impl.file("lib/data/services/dictionary_repository.dart")]
}

impl.Bind(ref.component("dictionary_data").operation("parse_categories")) {
    code = [impl.file("lib/data/services/dictionary_repository.dart")]
}

impl.Bind(ref.component("dictionary_data").operation("load_dictionary")) {
    code = [impl.file("lib/data/services/dictionary_repository.dart")]
}

impl.Bind(ref.component("app_state").operation("load")) {
    code = [impl.file("lib/state/kamus_state.dart")]
}

impl.Bind(ref.component("app_state").operation("hotswap_words")) {
    code = [impl.file("lib/state/kamus_state.dart")]
}

impl.Bind(ref.component("dictionary_data").operation("fetch_hf_snapshot")) {
    code = [impl.file("lib/data/services/dataset_update_service.dart")]
}

impl.Bind(ref.component("app_state").operation("update_from_huggingface")) {
    code = [impl.file("lib/state/kamus_state.dart")]
    verified_by = [impl.file("test/dataset_update_test.dart")]
}

impl.Bind(ref.component("app_state").operation("reset_bundled")) {
    code = [impl.file("lib/state/kamus_state.dart")]
}

impl.Bind(ref.component("preferences").operation("persist_custom_parquet")) {
    code = [impl.file("lib/data/services/preferences_service.dart")]
}

impl.Bind(ref.component("preferences").operation("clear_custom_parquet")) {
    code = [impl.file("lib/data/services/preferences_service.dart")]
}

impl.Bind(ref.component("app_state").state("active_dictionary")) {
    code = [impl.file("lib/state/kamus_state.dart")]
}

impl.Bind(ref.component("preferences").state("local_preferences")) {
    code = [impl.file("lib/data/services/preferences_service.dart")]
}

impl.Bind(ref.component("app_state")) {
    code = [impl.file("lib/state/kamus_state.dart")]
}

impl.Bind(ref.component("dictionary_data")) {
    code = [impl.file("lib/data/services/dictionary_repository.dart")]
}

impl.Bind(ref.component("preferences")) {
    code = [impl.file("lib/data/services/preferences_service.dart")]
}
