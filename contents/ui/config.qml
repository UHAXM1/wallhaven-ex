import "../code/wallhaven.js" as Wallhaven
import QtQuick
import QtQuick.Controls as QtControls2
import QtQuick.Dialogs
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.workspace.dbus as PDBus

ColumnLayout {
    // Keep PreviewImage / attribution keys; they are runtime state for the settings preview.

    id: root

    property var wallpaperConfiguration
    // Set by the wallpaper KCM / desktop config dialog; declared so loading does not warn.
    property var configDialog
    property alias formLayout: sourceForm
    readonly property var liveWallpaper: (typeof Plasmoid !== "undefined" && Plasmoid.wallpaperGraphicsObject) ? Plasmoid.wallpaperGraphicsObject : null
    readonly property string previewAttribution: {
        if (wallpaperConfiguration && wallpaperConfiguration.PreviewAttribution)
            return wallpaperConfiguration.PreviewAttribution;

        if (liveWallpaper && liveWallpaper.attributionText)
            return liveWallpaper.attributionText;

        return "";
    }
    readonly property string previewWallpaperId: {
        if (wallpaperConfiguration && wallpaperConfiguration.PreviewWallpaperId)
            return wallpaperConfiguration.PreviewWallpaperId;

        var match = /Wallhaven #([a-z0-9]+)/i.exec(previewAttribution);
        return match ? match[1] : "";
    }
    readonly property string previewThumbUrl: {
        if (previewWallpaperId)
            return Wallhaven.thumbUrlForId(previewWallpaperId);

        if (wallpaperConfiguration && wallpaperConfiguration.PreviewThumbUrl)
            return wallpaperConfiguration.PreviewThumbUrl;

        return "";
    }
    readonly property string previewFileUrl: {
        if (!wallpaperConfiguration)
            return "";

        var value = wallpaperConfiguration.PreviewImage;
        if (!value || value === "null")
            return "";

        return value;
    }
    readonly property string previewWallpaperDetails: {
        if (liveWallpaper && liveWallpaper.wallpaperDetailsText)
            return liveWallpaper.wallpaperDetailsText;

        if (wallpaperConfiguration && wallpaperConfiguration.PreviewWallpaperDetails)
            return wallpaperConfiguration.PreviewWallpaperDetails;

        return "";
    }
    // Key to use for requests made from this dialog: the one typed here, else
    // the one the wallpaper holds (with KWallet it is not in the settings file,
    // so the field above stays empty).
    readonly property string effectiveApiKey: {
        var typed = apiKeyField.text.trim();
        if (typed)
            return typed;

        return liveWallpaper && liveWallpaper.effectiveApiKey ? liveWallpaper.effectiveApiKey : "";
    }
    readonly property real previewWidth: Math.min(420, Math.max(280, width > 0 ? Math.round(width * 0.55) : 360))
    readonly property real previewHeight: Math.round(previewWidth * 9 / 16)
    property alias cfg_SearchText: searchTextField.text
    property alias cfg_ApiKey: apiKeyField.text
    property alias cfg_BrowseMode: browseModeCombo.currentValue
    property alias cfg_CollectionUser: collectionUserField.text
    property alias cfg_CollectionId: collectionIdField.text
    property alias cfg_RandomInterval: intervalSpin.value
    property alias cfg_SlideshowPaused: slideshowPausedCheck.checked
    property alias cfg_IntervalJitterPercent: jitterSpin.value
    property alias cfg_DayIntervalMin: dayIntervalSpin.value
    property alias cfg_NightIntervalMin: nightIntervalSpin.value
    property alias cfg_CrossfadeMs: crossfadeSpin.value
    property alias cfg_TransitionMode: transitionCombo.currentValue
    property alias cfg_ImageQuality: qualityCombo.currentValue
    property alias cfg_FileTypeFilter: fileTypeCombo.currentValue
    property alias cfg_Sortings: sortingsCombo.currentValue
    property alias cfg_LocalSortings: localSortingsCombo.currentValue
    property alias cfg_Order: orderCombo.currentValue
    property alias cfg_CategoryGeneral: generalCheck.checked
    property alias cfg_CategoryAnime: animeCheck.checked
    property alias cfg_CategoryPeople: peopleCheck.checked
    property alias cfg_PuritySfw: sfwCheck.checked
    property alias cfg_PuritySketchy: sketchyCheck.checked
    property alias cfg_PurityNsfw: nsfwCheck.checked
    property alias cfg_MinWidth: minWidthField.text
    property alias cfg_MinHeight: minHeightField.text
    property alias cfg_Ratio: ratioCombo.currentValue
    property alias cfg_ColorFilter: colorCombo.currentValue
    property alias cfg_TopRange: topRangeCombo.currentValue
    property alias cfg_ExactResolutions: resolutionsField.text
    property alias cfg_UseBlacklist: blacklistCheck.checked
    property alias cfg_DedupEnabled: dedupCheck.checked
    property alias cfg_PreferSharpMatches: preferSharpMatchesCheck.checked
    property alias cfg_KenBurnsEnabled: kenBurnsCheck.checked
    property alias cfg_KenBurnsSpeed: kenBurnsSpeedSpin.value
    property alias cfg_ImageEnhanceEnabled: imageEnhanceCheck.checked
    property alias cfg_EnhanceBrightness: enhanceBrightnessSpin.value
    property alias cfg_EnhanceContrast: enhanceContrastSpin.value
    property alias cfg_EnhanceSaturation: enhanceSaturationSpin.value
    property alias cfg_ShowAttribution: attributionCheck.checked
    property alias cfg_AttributionCorner: attributionCornerCombo.currentValue
    property alias cfg_AttributionAutoHideSec: attributionHideSpin.value
    property alias cfg_AttributionFontScale: attributionScaleSpin.value
    property alias cfg_RequestTimeoutSec: requestTimeoutSpin.value
    property alias cfg_RetryDelaySec: retryDelaySpin.value
    property alias cfg_RetryAttempts: retryAttemptsSpin.value
    property alias cfg_NotifyOnRefresh: notifyRefreshCheck.checked
    property alias cfg_NotifyOnError: notifyErrorCheck.checked
    property alias cfg_NotifyWithActions: notifyActionsCheck.checked
    property alias cfg_ShowStatusBanner: statusBannerCheck.checked
    property alias cfg_DiskCacheEnabled: diskCacheCheck.checked
    property alias cfg_DiskCacheMaxSlots: diskCacheSlotsSpin.value
    property alias cfg_DiskCacheMaxMb: diskCacheMaxMbSpin.value
    property alias cfg_CacheWarmCount: cacheWarmCountSpin.value
    property alias cfg_OfflineCacheFallback: offlineCacheCheck.checked
    property alias cfg_OfflineOnlyMode: offlineOnlyCheck.checked
    property alias cfg_OfflinePlaylistPinnedOnly: playlistPinnedCheck.checked
    property alias cfg_MeteredCacheOnly: meteredCacheCheck.checked
    property alias cfg_UpscaleEnabled: upscaleCheck.checked
    property alias cfg_CacheDownloadOriginal: cacheDownloadOriginalCheck.checked
    property alias cfg_PauseOnIdleEnabled: pauseIdleCheck.checked
    property alias cfg_IdlePauseMinutes: idlePauseMinutesSpin.value
    property alias cfg_SyncProfilesEnabled: syncProfilesCheck.checked
    property string cfg_SyncProfilesJson
    property alias cfg_PanelBlurStrength: panelBlurStrengthSpin.value
    property alias cfg_SettingsFilterHint: settingsSearchField.text
    property string cfg_WallpaperHistoryJson
    property string cfg_TagBlocklistJson
    property string cfg_TagFavoritesJson
    property string cfg_CollectionRotationJson
    property string cfg_TimeCapsulesJson
    property string cfg_SearchPresetsJson
    property string cfg_SavedSearchesJson
    property string cfg_SearchHistoryJson
    property alias cfg_UseKWalletForApiKey: kwalletCheck.checked
    property alias cfg_SettingsUiMode: settingsUiModeCombo.currentValue
    property alias cfg_LocalFolderPath: localFolderField.text
    property alias cfg_LocalFolderMaxDepth: localFolderDepthSpin.value
    property alias cfg_LocalFolderExclude: localFolderExcludeField.text
    property string cfg_LocalPlaylistsJson
    property alias cfg_ReducedMotion: reducedMotionCheck.checked
    property alias cfg_ScrubSecretsOnExport: scrubSecretsCheck.checked
    property alias cfg_SmartOfflineEnabled: smartOfflineCheck.checked
    property alias cfg_SmartOfflineDayAware: smartOfflineDayCheck.checked
    property alias cfg_OfflineTagQuery: offlineTagQueryField.text
    property string cfg_TripModeUntilMs
    property string cfg_SettingsUndoJson
    property string cacheBrowserFilter: ""
    property bool cacheBrowserPinnedOnly: false
    property string presetBrowserFilter: ""
    property string collectionSearchQuery: ""
    property string collectionUrlFieldText: ""
    property string savedSearchNameFieldText: ""
    readonly property bool uiSimple: String(cfg_SettingsUiMode || "simple") !== "advanced"
    property alias cfg_ControlBusEnabled: controlBusCheck.checked
    property alias cfg_SyncAdvanceEnabled: syncAdvanceCheck.checked
    property alias cfg_SyncAdvanceGroup: syncGroupField.text
    property alias cfg_VarietyMetadataEnabled: varietyCheck.checked
    property alias cfg_TimeOfDayEnabled: timeOfDayCheck.checked
    property alias cfg_DaySearch: daySearchField.text
    property alias cfg_NightSearch: nightSearchField.text
    property alias cfg_ScheduleEnabled: scheduleCheck.checked
    property alias cfg_WeekdaySearch: weekdaySearchField.text
    property alias cfg_WeekendSearch: weekendSearchField.text
    property alias cfg_CollectionRotationEnabled: collectionRotationCheck.checked
    property alias cfg_SyncLockScreen: lockScreenCheck.checked
    property alias cfg_PanelTintEnabled: panelTintCheck.checked
    property alias cfg_ParallaxEnabled: parallaxCheck.checked
    property alias cfg_ParallaxStrength: parallaxStrengthSpin.value
    property alias cfg_VarietyFolderPath: varietyFolderField.text
    property alias cfg_VarietySymlinkEnabled: varietySymlinkCheck.checked
    property alias cfg_VarietyWatchEnabled: varietyWatchCheck.checked
    property alias cfg_SetupWizardCompleted: setupWizardCompletedFlag.value
    property alias cfg_WallpaperOfDayEnabled: wallpaperOfDayCheck.checked
    property alias cfg_FavoritesRefreshMin: favoritesRefreshSpin.value
    property alias cfg_DebugLogEnabled: debugLogCheck.checked
    property alias cfg_AdaptivePreloadEnabled: adaptivePreloadCheck.checked
    property alias cfg_PreloadCount: preloadCountSpin.value
    property alias cfg_AutoPanelAccentEnabled: autoPanelAccentCheck.checked
    property alias cfg_PauseOnBatteryLow: pauseBatteryCheck.checked
    property alias cfg_BatteryLowThreshold: batteryThresholdSpin.value
    property alias cfg_PauseWhenInactive: pauseInactiveCheck.checked
    property alias cfg_SmartColorFromWallpaper: smartColorCheck.checked
    property alias cfg_MusicReactiveEnabled: musicReactiveCheck.checked
    property alias cfg_MusicReactiveIntensity: musicReactiveIntensitySpin.value
    property alias cfg_WeatherReactiveEnabled: weatherReactiveCheck.checked
    property alias cfg_WeatherLocation: weatherLocationField.text
    property alias cfg_AchievementsEnabled: achievementsCheck.checked
    property alias cfg_SystemThemeSyncEnabled: systemThemeSyncCheck.checked
    property alias cfg_ContextMenuReload: contextMenuReloadCheck.checked
    property alias cfg_ContextMenuNext: contextMenuNextCheck.checked
    property alias cfg_ContextMenuPrevious: contextMenuPreviousCheck.checked
    property alias cfg_ContextMenuPauseResume: contextMenuPauseResumeCheck.checked
    property alias cfg_ContextMenuSimilar: contextMenuSimilarCheck.checked
    property alias cfg_ContextMenuWallpaperInfo: contextMenuWallpaperInfoCheck.checked
    property alias cfg_ContextMenuCopyId: contextMenuCopyIdCheck.checked
    property alias cfg_ContextMenuCopyTags: contextMenuCopyTagsCheck.checked
    property alias cfg_ContextMenuCopyUrl: contextMenuCopyUrlCheck.checked
    property alias cfg_ContextMenuFavorite: contextMenuFavoriteCheck.checked
    property alias cfg_ContextMenuBlock: contextMenuBlockCheck.checked
    property alias cfg_ContextMenuOpenInBrowser: contextMenuOpenInBrowserCheck.checked
    property alias cfg_ContextMenuSave: contextMenuSaveCheck.checked
    property string settingsFilter: ""
    // Categories/purity/resolution filters only apply to Search browse mode.
    readonly property bool searchFilters: !root.uiSimple && browseModeCombo.currentValue === "search"
    readonly property var settingsFilterKeywords: [
        "search", "filter", "settings", "source", "tags", "query", "cache", "variety",
        "dbus", "slideshow", "blocklist", "preset", "presets", "history", "sync", "shortcut",
        "debug", "import", "export", "favorites", "collection", "interval", "transition",
        "attribution", "ken", "burns", "parallax", "panel", "battery", "offline", "kwallet",
        "toplist", "wotd", "refresh", "playback", "advanced", "similar", "quality",
        "music", "weather", "achievement", "streak", "milestone", "theme", "capsule",
        "swipe", "like", "dislike", "idle", "upscaler", "upscale", "original", "blur", "profile",
        "laptop", "metered", "seen", "duplicate", "duplicates", "repeats", "info", "bug", "github", "http",
        "playlist", "pinned", "health", "rate", "limit", "wallet", "secret", "account",
        "details", "url", "simple", "local", "folder", "motion", "effects",
        "accessibility", "scrub", "schema", "depth", "exclude", "excluded", "day", "night", "gallery",
        "compact", "pin", "unpin", "tag", "desktop", "context", "menu", "actions",
        "reload", "next", "previous", "pause", "resume", "copy", "save", "browser",
        "randomness", "jitter", "boosted", "mirror", "lock", "overlay", "overlays", "banner",
        "backup", "restore", "privacy", "format", "ratio", "resolution", "width", "height",
        "color", "brightness", "contrast", "saturation", "adjustments", "enhance", "sharpness", "sharp",
        "order", "sorting", "schedule", "date", "pack", "packs", "trip", "warm", "prune", "evict",
        "timeout", "retry", "network", "troubleshooting", "wizard", "welcome", "external", "control", "bus",
        "category", "categories", "purity", "sfw", "sketchy", "nsfw", "general", "anime", "people",
        "notifications", "notify", "accent", "gtk", "monitor", "monitors", "screen", "undo",
        "about", "author", "authors", "version", "license", "credits", "uhax", "mcdowell", "website", "package", "links",
    ]

    function rowVisible(keywords) {
        return fieldVisible(keywords);
    }

    function advancedVisible(keywords) {
        return !root.uiSimple && rowVisible(keywords);
    }


    property bool showSetupWizard: wallpaperConfiguration && !wallpaperConfiguration.SetupWizardCompleted
    property bool dbusPollCompleted: false
    property bool dbusPolledOnline: false
    property bool upscalerPollCompleted: false
    property string upscalerPolledPath: ""
    readonly property bool dbusServiceOnline: dbusPolledOnline
        || !!(liveWallpaper && liveWallpaper.dbusServiceAvailable)
    readonly property bool upscalerStatusKnown: upscalerPollCompleted
        || !!(liveWallpaper && liveWallpaper.upscalerStatusKnown)
    readonly property bool upscalerAvailable: (upscalerPollCompleted && upscalerPolledPath !== "")
        || !!(liveWallpaper && liveWallpaper.upscalerAvailable)
    property string varietyPreviewSearch: ""

    function fieldVisible(keywords) {
        if (!settingsFilter || !keywords || !keywords.length)
            return true;

        var needle = settingsFilter.toLowerCase();
        for (var i = 0; i < keywords.length; i++) {
            if (String(keywords[i]).toLowerCase().indexOf(needle) >= 0)
                return true;

        }
        return false;
    }

    function settingsFilterMatchesAny() {
        if (!settingsFilter)
            return true;

        var needle = settingsFilter.toLowerCase();
        for (var i = 0; i < settingsFilterKeywords.length; i++) {
            if (String(settingsFilterKeywords[i]).toLowerCase().indexOf(needle) >= 0)
                return true;
        }
        return false;
    }

    function importBundledPresets(presets, emptyMessage, successMessage) {
        if (!presets || !presets.length) {
            importExportStatus.text = emptyMessage;
            return;
        }

        var merged = Wallhaven.mergePresetLists(currentPresets(), presets);
        persistPresets(merged);
        if (presets[0] && presets[0].name) {
            for (var i = 0; i < merged.length; i++) {
                if (merged[i].name === presets[0].name) {
                    presetCombo.currentIndex = i;
                    break;
                }
            }
        }
        importExportStatus.text = successMessage;
    }

    function importCuratedPresets() {
        var curated = Wallhaven.bundledCuratedPresets();
        importBundledPresets(curated, i18n("Could not load curated presets."),
            i18n("Imported %1 curated preset(s).", curated.length));
    }

    function importCommunityPresets() {
        var community = Wallhaven.bundledCommunityPresets();
        importBundledPresets(community, i18n("Could not load community presets."),
            i18n("Imported %1 community preset(s).", community.length));
    }

    function importPresetFromUrlField() {
        if (!presetUrlField.text.trim())
            return ;

        if (liveWallpaper && liveWallpaper.importPresetFromUrl) {
            liveWallpaper.importPresetFromUrl(presetUrlField.text.trim());
            importExportStatus.text = i18n("Sent preset import request.");
        }
    }

    function resetSetupWizard() {
        if (!wallpaperConfiguration)
            return ;

        wallpaperConfiguration.SetupWizardCompleted = false;
        if (wallpaperConfiguration.writeConfig)
            wallpaperConfiguration.writeConfig();

        setupWizardCompletedFlag.value = false;
    }

    function shareSelectedPresetUrl() {
        var presets = currentPresets();
        if (presetCombo.currentIndex < 0 || presetCombo.currentIndex >= presets.length)
            return ;

        var url = Wallhaven.buildPresetShareUrl(presets[presetCombo.currentIndex]);
        settingsClipboardHelper.text = url;
        settingsClipboardHelper.selectAll();
        settingsClipboardHelper.copy();
        importExportStatus.text = i18n("Preset share URL copied.");
    }

    function finishSetupWizard() {
        if (!wallpaperConfiguration)
            return ;

        wallpaperConfiguration.SetupWizardCompleted = true;
        if (wallpaperConfiguration.writeConfig)
            wallpaperConfiguration.writeConfig();

        setupWizardCompletedFlag.value = true;
    }

    function refreshCacheModel() {
        cacheModel.clear();
        if (!liveWallpaper || !liveWallpaper.getCacheEntries)
            return ;

        var entries = Wallhaven.filterCacheEntries(
            liveWallpaper.getCacheEntries(),
            root.cacheBrowserFilter,
            root.cacheBrowserPinnedOnly,
        );
        for (var i = 0; i < entries.length; i++) {
            cacheModel.append(entries[i]);
        }
    }

    function tagBlocklistText() {
        return Wallhaven.parseTagBlocklist(cfg_TagBlocklistJson || "[]").join(", ");
    }

    function persistTagBlocklist(text) {
        var tags = String(text || "").split(",").map(function(tag) {
            return tag.trim();
        }).filter(function(tag) {
            return tag.length > 0;
        });
        cfg_TagBlocklistJson = Wallhaven.serializeTagBlocklist(tags);
    }

    function collectionRotationText() {
        return Wallhaven.formatCollectionRotationLines(Wallhaven.parseCollectionRotation(cfg_CollectionRotationJson || "[]"));
    }

    function persistCollectionRotation(text) {
        var entries = Wallhaven.parseCollectionRotationLines(text);
        cfg_CollectionRotationJson = Wallhaven.serializeCollectionRotation(entries);
    }

    function timeCapsuleText() {
        return Wallhaven.formatTimeCapsuleLines(Wallhaven.parseTimeCapsules(cfg_TimeCapsulesJson || "[]"));
    }

    function persistTimeCapsules(text) {
        var entries = Wallhaven.parseTimeCapsuleLines(text);
        cfg_TimeCapsulesJson = Wallhaven.serializeTimeCapsules(entries);
    }

    function favoriteTagsText() {
        return Wallhaven.parseTagFavorites(cfg_TagFavoritesJson || "[]").join(", ");
    }

    function persistFavoriteTags(text) {
        var tags = String(text || "").split(",").map(function(t) {
            return t.trim();
        }).filter(function(t) {
            return t;
        });
        cfg_TagFavoritesJson = Wallhaven.serializeTagBlocklist(tags);
    }

    function currentHistoryEntries() {
        if (liveWallpaper && liveWallpaper.wallpaperHistoryEntries && liveWallpaper.wallpaperHistoryEntries.length)
            return liveWallpaper.wallpaperHistoryEntries;

        if (liveWallpaper && liveWallpaper.getWallpaperHistory) {
            var live = liveWallpaper.getWallpaperHistory();
            if (live && live.length)
                return live;

        }
        var raw = cfg_WallpaperHistoryJson || "";
        if (!raw && wallpaperConfiguration)
            raw = wallpaperConfiguration.WallpaperHistoryJson || "";

        return Wallhaven.parseWallpaperHistory(raw || "[]");
    }

    function refreshHistoryModel() {
        var entries = currentHistoryEntries();
        historyModel.clear();
        for (var i = entries.length - 1; i >= 0; i--) {
            historyModel.append({
                id: String(entries[i].id || ""),
                thumbUrl: String(entries[i].thumbUrl || Wallhaven.thumbUrlForId(entries[i].id)),
                ts: Number(entries[i].ts) || 0,
            });
        }
    }

    function saveConfig() {
    }

    function currentPresets() {
        return Wallhaven.parseSearchPresets(cfg_SearchPresetsJson || "[]");
    }

    function setComboValue(combo, value) {
        if (!combo || value === undefined || value === null)
            return;

        var model = combo.model;
        if (!model)
            return;

        for (var i = 0; i < model.length; i++) {
            if (model[i] && model[i].value === value) {
                combo.currentIndex = i;
                return;
            }
        }
    }

    function applySearchPreset(preset) {
        if (!preset || !wallpaperConfiguration)
            return;

        var normalized = Wallhaven.normalizeSearchPreset(preset);
        Wallhaven.applyPresetToConfig(preset, wallpaperConfiguration);
        if (normalized.SearchText !== undefined)
            searchTextField.text = normalized.SearchText;

        root.setComboValue(sortingsCombo, normalized.Sortings);
        root.setComboValue(orderCombo, normalized.Order);
        root.setComboValue(topRangeCombo, normalized.TopRange);
        root.setComboValue(ratioCombo, normalized.Ratio);
        root.setComboValue(colorCombo, normalized.ColorFilter);
        if (normalized.CategoryGeneral !== undefined)
            generalCheck.checked = normalized.CategoryGeneral;

        if (normalized.CategoryAnime !== undefined)
            animeCheck.checked = normalized.CategoryAnime;

        if (normalized.CategoryPeople !== undefined)
            peopleCheck.checked = normalized.CategoryPeople;

        if (normalized.PuritySfw !== undefined)
            sfwCheck.checked = normalized.PuritySfw;

        if (normalized.PuritySketchy !== undefined)
            sketchyCheck.checked = normalized.PuritySketchy;

        if (normalized.PurityNsfw !== undefined)
            nsfwCheck.checked = normalized.PurityNsfw;

        if (normalized.MinWidth !== undefined)
            minWidthField.text = normalized.MinWidth;

        if (normalized.MinHeight !== undefined)
            minHeightField.text = normalized.MinHeight;

        if (normalized.ExactResolutions !== undefined)
            resolutionsField.text = normalized.ExactResolutions;

        if (normalized.UseBlacklist !== undefined)
            blacklistCheck.checked = normalized.UseBlacklist;

        if (normalized.TimeOfDayEnabled !== undefined)
            timeOfDayCheck.checked = normalized.TimeOfDayEnabled;

        if (normalized.DaySearch !== undefined)
            daySearchField.text = normalized.DaySearch;

        if (normalized.NightSearch !== undefined)
            nightSearchField.text = normalized.NightSearch;

        if (wallpaperConfiguration.writeConfig)
            wallpaperConfiguration.writeConfig();

        if (liveWallpaper && liveWallpaper.reloadWallpaper)
            liveWallpaper.reloadWallpaper();

    }

    function currentLocalPlaylists() {
        return Wallhaven.parseLocalPlaylists(cfg_LocalPlaylistsJson || "[]");
    }

    function persistLocalPlaylists(entries) {
        cfg_LocalPlaylistsJson = Wallhaven.serializeLocalPlaylists(entries || []);
    }

    function saveCurrentLocalPlaylist() {
        var name = localPlaylistNameField.text.trim();
        var folder = localFolderField.text.trim();
        if (!name || !folder) {
            importExportStatus.text = i18n("Name and folder path are required to save a local playlist.");
            return;
        }
        var entries = currentLocalPlaylists().slice();
        var playlist = {
            name: name,
            path: folder,
            maxDepth: localFolderDepthSpin.value,
            exclude: localFolderExcludeField.text,
            sortings: localSortingsCombo.currentValue || "ascending",
        };
        var replaced = false;
        for (var i = 0; i < entries.length; i++) {
            if (entries[i].name === name) {
                entries[i] = playlist;
                replaced = true;
                break;
            }
        }
        if (!replaced)
            entries.push(playlist);
        persistLocalPlaylists(entries);
        importExportStatus.text = i18n("Saved local playlist \"%1\".", name);
    }

    function persistPresets(presets) {
        cfg_SearchPresetsJson = Wallhaven.serializeSearchPresets(presets || []);
        presetCombo.model = presets || [];
    }

    function buildCurrentConfigObject() {
        return Wallhaven.buildPresetSnapshotFromCfg({
            SearchText: cfg_SearchText,
            BrowseMode: cfg_BrowseMode,
            CollectionUser: cfg_CollectionUser,
            CollectionId: cfg_CollectionId,
            Sortings: cfg_Sortings,
            LocalSortings: cfg_LocalSortings,
            Order: cfg_Order,
            TopRange: cfg_TopRange,
            CategoryGeneral: cfg_CategoryGeneral,
            CategoryAnime: cfg_CategoryAnime,
            CategoryPeople: cfg_CategoryPeople,
            PuritySfw: cfg_PuritySfw,
            PuritySketchy: cfg_PuritySketchy,
            PurityNsfw: cfg_PurityNsfw,
            MinWidth: cfg_MinWidth,
            MinHeight: cfg_MinHeight,
            Ratio: cfg_Ratio,
            ColorFilter: cfg_ColorFilter,
            ExactResolutions: cfg_ExactResolutions,
            UseBlacklist: cfg_UseBlacklist,
            DedupEnabled: cfg_DedupEnabled,
            PreferSharpMatches: cfg_PreferSharpMatches,
            FileTypeFilter: cfg_FileTypeFilter,
            TagBlocklistJson: cfg_TagBlocklistJson,
            TagFavoritesJson: cfg_TagFavoritesJson,
            TimeOfDayEnabled: cfg_TimeOfDayEnabled,
            DaySearch: cfg_DaySearch,
            NightSearch: cfg_NightSearch,
            ScheduleEnabled: cfg_ScheduleEnabled,
            WeekdaySearch: cfg_WeekdaySearch,
            WeekendSearch: cfg_WeekendSearch,
            WallpaperOfDayEnabled: cfg_WallpaperOfDayEnabled,
        });
    }

    function exportSettingsToClipboard() {
        if (!wallpaperConfiguration)
            return ;

        var json = Wallhaven.exportSettingsSnapshot(wallpaperConfiguration);
        settingsClipboardHelper.text = json;
        settingsClipboardHelper.selectAll();
        settingsClipboardHelper.copy();
        importExportStatus.text = i18n("Settings copied to clipboard as JSON.");
    }

    function importSettingsFromText(raw) {
        if (!wallpaperConfiguration)
            return ;

        try {
            var settings = Wallhaven.importSettingsSnapshot(raw);
            var keys = Object.keys(settings);
            for (var i = 0; i < keys.length; i++) {
                wallpaperConfiguration[keys[i]] = settings[keys[i]];
            }
            if (wallpaperConfiguration.writeConfig)
                wallpaperConfiguration.writeConfig();

            if (liveWallpaper && liveWallpaper.reloadWallpaper)
                liveWallpaper.reloadWallpaper();

            importExportStatus.text = i18n("Settings imported.");
        } catch (e) {
            importExportStatus.text = i18n("Could not import settings file.");
        }
    }

    readonly property real tabBottomPadding: Math.round(Kirigami.Units.gridUnit * 1.25)

    Layout.fillWidth: true
    Layout.bottomMargin: Kirigami.Units.smallSpacing
    implicitHeight: Math.max(previewColumn.implicitHeight + settingsModeRow.implicitHeight + (root.uiSimple ? essentialsForm.implicitHeight : tabBar.implicitHeight + Math.max(tabs.implicitHeight, tabs.Layout.preferredHeight) + tabs.Layout.bottomMargin) + (setupWizardPanel.visible ? setupWizardPanel.implicitHeight : 0) + Kirigami.Units.gridUnit, 420)
    spacing: Kirigami.Units.smallSpacing
    Component.onCompleted: {
        refreshHistoryModel();
        refreshCacheModel();
    }

    QtObject {
        id: setupWizardCompletedFlag

        property bool value: wallpaperConfiguration ? wallpaperConfiguration.SetupWizardCompleted : true
    }

    ListModel {
        id: cacheModel
    }

    ListModel {
        id: historyModel
    }

    TextEdit {
        id: settingsClipboardHelper

        visible: false
        width: 1
        height: 1
    }

    QtControls2.Label {
        id: importExportStatus

        Layout.fillWidth: true
        wrapMode: Text.WordWrap
        opacity: 0.7
        visible: text !== ""
    }

    Timer {
        interval: 4000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            root.refreshHistoryModel();
            // The running wallpaper already tracks the helper and the upscaler
            // (dbusServiceOnline / upscaler* read it); only ask ourselves when
            // Wallhaven is not the active wallpaper yet.
            if (liveWallpaper) {
                root.dbusPolledOnline = false;
                root.upscalerPollCompleted = false;
                root.dbusPollCompleted = true;
                return;
            }
            if (typeof PDBus === "undefined" || !PDBus.SessionBus) {
                root.dbusPollCompleted = true;
                root.dbusPolledOnline = !!(liveWallpaper && liveWallpaper.dbusServiceAvailable);
                return;
            }
            var msg = new PDBus.dbusMessage({
                service: "org.uhax.wallhavenex",
                path: "/Wallhaven",
                iface: "org.uhax.wallhavenex",
                member: "Ping",
                signature: "",
                arguments: [],
            });
            PDBus.SessionBus.asyncCall(msg, function() {
                root.dbusPolledOnline = true;
                root.dbusPollCompleted = true;
                var upscaleMsg = new PDBus.dbusMessage({
                    service: "org.uhax.wallhavenex",
                    path: "/Wallhaven",
                    iface: "org.uhax.wallhavenex",
                    member: "UpscalerAvailable",
                    signature: "",
                    arguments: [],
                });
                PDBus.SessionBus.asyncCall(upscaleMsg, function(reply) {
                    root.upscalerPolledPath = Wallhaven.dbusReplyAsString(reply);
                    root.upscalerPollCompleted = true;
                }, function() {
                    root.upscalerPolledPath = "";
                    root.upscalerPollCompleted = true;
                });
            }, function() {
                root.dbusPolledOnline = false;
                root.dbusPollCompleted = true;
                root.upscalerPolledPath = "";
                root.upscalerPollCompleted = true;
            });
        }
    }

    Kirigami.InlineMessage {
        Layout.fillWidth: true
        visible: root.dbusPollCompleted && !root.dbusServiceOnline
        type: Kirigami.MessageType.Warning
        text: i18n("Wallhaven Ex D-Bus service is not running. Run: systemctl --user enable --now wallhavenex-dbus.service")
    }

    ColumnLayout {
        id: setupWizardPanel

        Layout.fillWidth: true
        visible: root.showSetupWizard
        spacing: Kirigami.Units.smallSpacing

        Kirigami.InlineMessage {
            Layout.fillWidth: true
            type: Kirigami.MessageType.Information
            text: i18n("Welcome to Wallhaven Ex")
        }

        Kirigami.FormLayout {
            Layout.fillWidth: true
            twinFormLayouts: typeof appearanceRoot !== "undefined" ? [appearanceRoot.parentLayout] : []

            QtControls2.Label {
                Kirigami.FormData.label: i18n("Getting started:")
                visible: rowVisible(["getting", "started", "welcome", "wizard"])
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                text: i18n("Optional API key for NSFW and favorites. Later, explore Offline cache playlists or local folders (All settings → Source) and smart offline options (All settings → Account & Cache).")
            }

            QtControls2.TextField {
                id: wizardApiKeyField

                Kirigami.FormData.label: i18n("API key:")
                visible: rowVisible(["api", "key", "welcome", "wizard"])
                Layout.fillWidth: true
                placeholderText: i18n("Optional — needed for NSFW and favorites")
                echoMode: TextInput.Password
                text: apiKeyField.text
                onTextEdited: apiKeyField.text = text
                hoverEnabled: true
                QtControls2.ToolTip.visible: hovered
                QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                QtControls2.ToolTip.text: i18n("Optional Wallhaven account API key. Needed for NSFW results, favorites, and private collections. You can later move it into KWallet under Account & Cache.")
            }

            QtControls2.TextField {
                id: wizardSearchField

                Kirigami.FormData.label: i18n("Search query:")
                visible: rowVisible(["search", "query", "welcome", "wizard"])
                Layout.fillWidth: true
                placeholderText: i18n("Search tags, e.g. nature landscape")
                text: searchTextField.text
                onTextEdited: searchTextField.text = text
                hoverEnabled: true
                QtControls2.ToolTip.visible: hovered
                QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                QtControls2.ToolTip.text: i18n("Space-separated Wallhaven tags or keywords. Prefix with + to require a tag or - to exclude one.")
            }

            QtControls2.SpinBox {
                id: wizardIntervalSpin

                Kirigami.FormData.label: i18n("Change interval (min):")
                visible: rowVisible(["slideshow", "interval", "min", "welcome", "wizard"])
                from: 0
                to: intervalSpin.to
                // Mirror only; write back on user edits. The old 30-min fallback and
                // 240 cap rewrote the real interval just by opening settings.
                value: intervalSpin.value
                onValueModified: intervalSpin.value = value
                hoverEnabled: true
                QtControls2.ToolTip.visible: hovered
                QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                QtControls2.ToolTip.text: i18n("Minutes between automatic wallpaper changes. Set to 0 for manual changes only.")
            }

            QtControls2.Button {
                Kirigami.FormData.label: i18n("Starter presets:")
                visible: rowVisible(["presets", "preset", "welcome", "wizard"])
                text: i18n("Import curated presets")
                onClicked: root.importCuratedPresets()
                hoverEnabled: true
                QtControls2.ToolTip.visible: hovered
                QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                QtControls2.ToolTip.text: i18n("Adds bundled curated search presets to your Saved presets list without replacing any existing presets.")
            }

            QtControls2.Label {
                Kirigami.FormData.label: i18n("Setup status:")
                visible: rowVisible(["setup", "status", "dbus", "wizard"])
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                opacity: 0.85
                text: root.dbusServiceOnline
                    ? i18n("D-Bus service: online")
                    : i18n("D-Bus service: offline — run: systemctl --user enable --now wallhavenex-dbus.service")
            }

            QtControls2.Label {
                Kirigami.FormData.label: " "
                visible: rowVisible(["setup", "status", "upscaler", "upscale", "wizard"])
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                opacity: 0.85
                text: {
                    if (!root.upscalerStatusKnown)
                        return i18n("Upscaler: checking…");
                    return root.upscalerAvailable
                        ? i18n("Upscaler: realesrgan-ncnn-vulkan found")
                        : i18n("Upscaler: not installed (optional)");
                }
            }

            QtControls2.Label {
                Kirigami.FormData.label: " "
                visible: rowVisible(["setup", "status", "shortcut", "wizard"])
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                opacity: 0.7
                text: i18n("Shortcuts: ./dev-helper.sh install-shortcuts (Meta+Ctrl+Alt+arrows)")
            }

            RowLayout {
                Kirigami.FormData.label: " "

                Item {
                    Layout.fillWidth: true
                }

                QtControls2.Button {
                    text: i18n("Skip")
                    onClicked: root.finishSetupWizard()
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Dismiss the welcome wizard without changing settings. You can reopen it later under Maintenance.")
                }

                QtControls2.Button {
                    text: i18n("Finish")
                    onClicked: {
                        if (wallpaperConfiguration) {
                            wallpaperConfiguration.RandomInterval = Math.max(wallpaperConfiguration.RandomInterval, wizardIntervalSpin.value);
                            if (wizardSearchField.text.trim()) {
                                wallpaperConfiguration.SearchText = wizardSearchField.text.trim();
                                wallpaperConfiguration.BrowseMode = "search";
                            }
                            if (wallpaperConfiguration.writeConfig)
                                wallpaperConfiguration.writeConfig();

                        }
                        root.finishSetupWizard();
                    }
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Save these initial settings and close the welcome wizard.")
                }

            }

        }

    }

    // Current wallpaper: landscape preview above description, centered
    ColumnLayout {
        id: previewColumn

        Layout.fillWidth: true
        Layout.alignment: Qt.AlignHCenter
        Layout.topMargin: Kirigami.Units.smallSpacing
        Layout.bottomMargin: Kirigami.Units.smallSpacing
        Layout.maximumWidth: Math.min(root.previewWidth + Kirigami.Units.largeSpacing * 2, root.width)
        spacing: Kirigami.Units.smallSpacing

        Kirigami.Heading {
            text: i18n("Current Wallpaper")
            level: 3
            Layout.alignment: Qt.AlignHCenter
        }

        Rectangle {
            id: previewFrame

            Layout.preferredWidth: root.previewWidth
            Layout.preferredHeight: root.previewHeight
            Layout.alignment: Qt.AlignHCenter
            color: Kirigami.Theme.backgroundColor
            border.color: Kirigami.Theme.disabledTextColor
            border.width: 1
            radius: Kirigami.Units.smallSpacing
            clip: true

            // Prefer Wallhaven thumb; cache is a screen-grab fallback.
            Image {
                id: thumbPreviewImage

                anchors.fill: parent
                anchors.margins: 1
                fillMode: Image.PreserveAspectCrop
                source: root.previewThumbUrl
                asynchronous: true
                cache: false
                visible: status === Image.Ready
            }

            Image {
                id: filePreviewImage

                anchors.fill: parent
                anchors.margins: 1
                fillMode: Image.PreserveAspectCrop
                source: root.previewFileUrl
                asynchronous: true
                cache: false
                visible: !thumbPreviewImage.visible && status === Image.Ready
            }

            Kirigami.Icon {
                anchors.centerIn: parent
                width: Kirigami.Units.iconSizes.large
                height: width
                source: (root.previewFileUrl || root.previewThumbUrl) ? "image-loading" : "image-x-generic"
                visible: !thumbPreviewImage.visible && !filePreviewImage.visible
            }

        }

        QtControls2.Label {
            Layout.fillWidth: true
            Layout.maximumWidth: root.previewWidth
            Layout.alignment: Qt.AlignHCenter
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            text: root.previewAttribution !== "" ? root.previewAttribution : i18n("No wallpaper loaded yet. Apply Wallhaven Ex as the wallpaper type and wait for the first image.")
            opacity: root.previewAttribution !== "" ? 1 : 0.7
        }

        QtControls2.Label {
            Layout.fillWidth: true
            Layout.maximumWidth: root.previewWidth
            Layout.alignment: Qt.AlignHCenter
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            font.pointSize: Kirigami.Theme.smallFont.pointSize
            opacity: 0.85
            visible: root.previewWallpaperDetails !== ""
            text: root.previewWallpaperDetails
        }

        QtControls2.Label {
            Layout.fillWidth: true
            Layout.maximumWidth: root.previewWidth
            Layout.alignment: Qt.AlignHCenter
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            font.pointSize: Kirigami.Theme.smallFont.pointSize
            opacity: 0.7
            text: i18n("Tip: Right-click the desktop for quick actions (customize them under All settings → Context Menu).")
        }

    }

    QtObject {
        id: apiKeyValidator

        property bool checking: false
        property string statusText: ""

        function validate() {
            statusText = "";
            if (!root.effectiveApiKey) {
                statusText = i18n("Enter an API key first.");
                return ;
            }
            checking = true;
            var xhr = new XMLHttpRequest();
            xhr.open("GET", Wallhaven.buildSettingsUrl(root.effectiveApiKey));
            xhr.timeout = 15000;
            xhr.onreadystatechange = function() {
                if (xhr.readyState !== XMLHttpRequest.DONE)
                    return ;

                checking = false;
                if (xhr.status === 200) {
                    statusText = i18n("API key is valid.");
                    if (wallpaperConfiguration)
                        wallpaperConfiguration.ApiKeyValid = true;

                } else {
                    statusText = i18n("API key validation failed (%1).", xhr.status);
                    if (wallpaperConfiguration)
                        wallpaperConfiguration.ApiKeyValid = false;

                }
            };
            xhr.onerror = function() {
                checking = false;
                statusText = i18n("Network error while validating API key.");
            };
            xhr.send();
        }

    }

    QtObject {
        id: searchValidator

        property bool checking: false
        property string statusText: ""

        function testSearch() {
            statusText = "";
            checking = true;
            var cfg = root.buildCurrentConfigObject();
            cfg.FileTypeFilter = fileTypeCombo.currentValue;
            cfg.ApiKey = root.effectiveApiKey;
            cfg.Sortings = sortingsCombo.currentValue;
            cfg.Order = orderCombo.currentValue;
            cfg.TopRange = topRangeCombo.currentValue;
            var state = {
                "page": 1,
                "seed": "test",
                "searchQuery": searchTextField.text,
                "screenWidth": 1920,
                "screenHeight": 1080
            };
            var xhr = new XMLHttpRequest();
            xhr.open("GET", Wallhaven.buildSearchUrl(cfg, state));
            xhr.timeout = 20000;
            xhr.onreadystatechange = function() {
                if (xhr.readyState !== XMLHttpRequest.DONE)
                    return ;

                checking = false;
                if (xhr.status !== 200) {
                    statusText = i18n("Search test failed (%1).", xhr.status);
                    return ;
                }
                try {
                    var json = JSON.parse(xhr.responseText);
                    var total = json.meta && json.meta.total !== undefined ? json.meta.total : 0;
                    statusText = i18n("Search test: %1 result(s).", total);
                } catch (e) {
                    statusText = i18n("Could not parse search response.");
                }
            };
            xhr.onerror = function() {
                checking = false;
                statusText = i18n("Network error during search test.");
            };
            xhr.send();
        }

    }

    QtObject {
        id: collectionsLoader

        property var entries: []
        property var allEntries: []
        property bool loading: false
        property string errorText: ""

        function refresh() {
            errorText = "";
            entries = [];
            allEntries = [];
            var user = collectionUserField.text.trim();
            var url = "";
            if (user) {
                url = Wallhaven.buildCollectionsUrlForUser(user, root.effectiveApiKey);
            } else if (root.effectiveApiKey) {
                url = Wallhaven.buildCollectionsUrl(root.effectiveApiKey);
            } else {
                errorText = i18n("Enter an API key or a collection username first.");
                return;
            }
            loading = true;
            var xhr = new XMLHttpRequest();
            xhr.open("GET", url);
            xhr.setRequestHeader("Accept", "application/json");
            xhr.timeout = 30000;
            xhr.onreadystatechange = function() {
                if (xhr.readyState !== XMLHttpRequest.DONE)
                    return ;

                loading = false;
                if (xhr.status === 200) {
                    try {
                        allEntries = Wallhaven.parseCollectionsResponse(JSON.parse(xhr.responseText));
                        applyFilter();
                        if (!allEntries.length)
                            errorText = i18n("No collections found.");
                        else
                            syncPickerSelection();
                    } catch (e) {
                        errorText = i18n("Could not parse collections response.");
                    }
                } else {
                    errorText = i18n("Failed to load collections (%1).", xhr.status);
                }
            };
            xhr.onerror = function() {
                loading = false;
                errorText = i18n("Network error while loading collections.");
            };
            xhr.ontimeout = function() {
                loading = false;
                errorText = i18n("Timed out while loading collections.");
            };
            xhr.send();
        }

        function applyFilter() {
            entries = Wallhaven.filterCollectionsByQuery(allEntries, root.collectionSearchQuery);
            if (allEntries.length && !entries.length)
                errorText = i18n("No collections match “%1”.", root.collectionSearchQuery);
            else if (entries.length)
                errorText = "";
        }

        function applySelection(index) {
            if (index < 0 || index >= entries.length)
                return ;

            var entry = entries[index];
            collectionUserField.text = entry.username;
            collectionIdField.text = entry.id;
        }

        function applyShareUrl(raw) {
            var parsed = Wallhaven.parseCollectionShareUrl(raw);
            if (!parsed) {
                errorText = i18n("Could not parse collection URL. Use https://wallhaven.cc/collections/user/id");
                return;
            }
            collectionUserField.text = parsed.username;
            collectionIdField.text = parsed.id;
            errorText = "";
            refresh();
        }

        function syncPickerSelection() {
            for (var i = 0; i < entries.length; i++) {
                if (entries[i].id === collectionIdField.text && entries[i].username === collectionUserField.text) {
                    collectionPickerCombo.currentIndex = i;
                    return ;
                }
            }
        }

    }

    // Essentials ↔ All settings, plus the settings filter (All settings only).
    RowLayout {
        id: settingsModeRow

        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing

        QtControls2.Label {
            text: i18n("View:")
        }

        QtControls2.ComboBox {
            id: settingsUiModeCombo

            textRole: "label"
            valueRole: "value"
            model: [{
                "label": i18n("Essentials"),
                "value": "simple"
            }, {
                "label": i18n("All settings"),
                "value": "advanced"
            }]
            hoverEnabled: true
            QtControls2.ToolTip.visible: hovered
            QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
            QtControls2.ToolTip.text: i18n("Switch between a compact list of common options (Essentials) and the full tabbed configuration view (All settings).")
        }

        QtControls2.TextField {
            id: settingsSearchField

            Layout.fillWidth: true
            visible: !root.uiSimple
            placeholderText: i18n("Filter settings…")
            onTextChanged: root.settingsFilter = text.trim()
            hoverEnabled: true
            QtControls2.ToolTip.visible: hovered
            QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
            QtControls2.ToolTip.text: i18n("Filter visible settings across tabs by keyword (for example: cache, kwallet, parallax, backup, or context menu).")
        }

        Item {
            Layout.fillWidth: true
            visible: root.uiSimple
        }

    }

    QtControls2.Label {
        Layout.fillWidth: true
        wrapMode: Text.WordWrap
        opacity: 0.65
        visible: !root.uiSimple && root.settingsFilter !== "" && !root.settingsFilterMatchesAny()
        text: i18n("No settings match “%1”. Try another tab or clear the filter.", root.settingsFilter)
    }

    // Essentials: the handful of options most people change. Every control mirrors
    // the real one in All settings (which owns the cfg_ alias) and writes back only
    // on user edits, so switching views never changes a setting by itself.
    Kirigami.FormLayout {
        id: essentialsForm

        Layout.fillWidth: true
        visible: root.uiSimple
        twinFormLayouts: typeof appearanceRoot !== "undefined" ? [appearanceRoot.parentLayout] : []

        QtControls2.ComboBox {
            Kirigami.FormData.label: i18n("Wallpaper source:")
            textRole: "label"
            valueRole: "value"
            model: browseModeCombo.model
            currentIndex: browseModeCombo.currentIndex
            onActivated: function(index) {
                browseModeCombo.currentIndex = index;
            }
            hoverEnabled: true
            QtControls2.ToolTip.visible: hovered
            QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
            QtControls2.ToolTip.text: i18n("Choose where wallpapers are fetched from: Wallhaven search, similar to current, a collection, account favorites, offline cache playlist, or a local folder.")
        }

        QtControls2.TextField {
            Kirigami.FormData.label: i18n("Search query:")
            Layout.fillWidth: true
            visible: browseModeCombo.currentValue === "search"
            placeholderText: i18n("Search tags, e.g. nature landscape")
            text: searchTextField.text
            onTextEdited: searchTextField.text = text
            hoverEnabled: true
            QtControls2.ToolTip.visible: hovered
            QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
            QtControls2.ToolTip.text: i18n("Space-separated Wallhaven tags or keywords. Use +tag to require a tag or -tag to exclude it. Leave blank to browse everything matching your filters.")
        }

        QtControls2.Label {
            Kirigami.FormData.label: " "
            Layout.fillWidth: true
            visible: browseModeCombo.currentValue !== "search"
            wrapMode: Text.WordWrap
            opacity: 0.7
            text: i18n("Configure this source under All settings → Source.")
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Categories:")
            visible: browseModeCombo.currentValue === "search"

            QtControls2.CheckBox {
                text: i18n("General")
                checked: generalCheck.checked
                onToggled: generalCheck.checked = checked
                hoverEnabled: true
                QtControls2.ToolTip.visible: hovered
                QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                QtControls2.ToolTip.text: i18n("Include Wallhaven's General category (landscapes, photography, digital art, abstract, etc.).")
            }

            QtControls2.CheckBox {
                text: i18n("Anime")
                checked: animeCheck.checked
                onToggled: animeCheck.checked = checked
                hoverEnabled: true
                QtControls2.ToolTip.visible: hovered
                QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                QtControls2.ToolTip.text: i18n("Include Wallhaven's Anime and manga artwork category.")
            }

            QtControls2.CheckBox {
                text: i18n("People")
                checked: peopleCheck.checked
                onToggled: peopleCheck.checked = checked
                hoverEnabled: true
                QtControls2.ToolTip.visible: hovered
                QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                QtControls2.ToolTip.text: i18n("Include Wallhaven's People category (portraits, cosplay, and photography featuring people).")
            }

        }

        RowLayout {
            Kirigami.FormData.label: i18n("Purity:")
            visible: browseModeCombo.currentValue === "search"

            QtControls2.CheckBox {
                text: i18n("SFW")
                checked: sfwCheck.checked
                onToggled: sfwCheck.checked = checked
                hoverEnabled: true
                QtControls2.ToolTip.visible: hovered
                QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                QtControls2.ToolTip.text: i18n("Include Safe For Work wallpapers.")
            }

            QtControls2.CheckBox {
                text: i18n("Sketchy")
                checked: sketchyCheck.checked
                onToggled: sketchyCheck.checked = checked
                hoverEnabled: true
                QtControls2.ToolTip.visible: hovered
                QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                QtControls2.ToolTip.text: i18n("Include suggestive or mildly mature (Sketchy) wallpapers.")
            }

            QtControls2.CheckBox {
                text: i18n("NSFW")
                checked: nsfwCheck.checked
                onToggled: nsfwCheck.checked = checked
                hoverEnabled: true
                QtControls2.ToolTip.visible: hovered
                QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                QtControls2.ToolTip.text: i18n("Include Not Safe For Work wallpapers. Requires a valid Wallhaven API key.")
            }

        }

        RowLayout {
            Kirigami.FormData.label: i18n("Change every:")

            QtControls2.SpinBox {
                from: intervalSpin.from
                to: intervalSpin.to
                value: intervalSpin.value
                onValueModified: intervalSpin.value = value
                hoverEnabled: true
                QtControls2.ToolTip.visible: hovered
                QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                QtControls2.ToolTip.text: i18n("How often to advance to a new wallpaper, in minutes. Set to 0 to only change manually.")
            }

            QtControls2.Label {
                text: i18n("minutes (0 = manual only)")
            }

        }

        QtControls2.CheckBox {
            Kirigami.FormData.label: i18n("Slideshow:")
            text: i18n("Pause automatic changes")
            checked: slideshowPausedCheck.checked
            onToggled: slideshowPausedCheck.checked = checked
            hoverEnabled: true
            QtControls2.ToolTip.visible: hovered
            QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
            QtControls2.ToolTip.text: i18n("Temporarily stop the slideshow timer while keeping your interval saved. Can also be toggled from the desktop right-click menu.")
        }

        QtControls2.ComboBox {
            Kirigami.FormData.label: i18n("Transition:")
            textRole: "label"
            model: transitionCombo.model
            currentIndex: transitionCombo.currentIndex
            onActivated: function(index) {
                transitionCombo.currentIndex = index;
            }
            hoverEnabled: true
            QtControls2.ToolTip.visible: hovered
            QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
            QtControls2.ToolTip.text: i18n("Animation used when switching from one wallpaper to the next. Adjust transition duration under All settings → Slideshow & Effects.")
        }

        // Ken Burns and parallax move the image all the time; keep them in sight
        // here so a zooming wallpaper can be traced back to its setting.
        ColumnLayout {
            Kirigami.FormData.label: i18n("Motion:")
            spacing: 0

            QtControls2.CheckBox {
                text: i18n("Ken Burns (slow pan and zoom)")
                enabled: !reducedMotionCheck.checked
                checked: kenBurnsCheck.checked
                onToggled: kenBurnsCheck.checked = checked
                hoverEnabled: true
                QtControls2.ToolTip.visible: hovered
                QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                QtControls2.ToolTip.text: i18n("Continuously pans and gently zooms into the active wallpaper. Speed can be fine-tuned under Slideshow & Effects.")
            }

            QtControls2.CheckBox {
                text: i18n("Parallax (gentle screen-wide pan)")
                enabled: !reducedMotionCheck.checked
                checked: parallaxCheck.checked
                onToggled: parallaxCheck.checked = checked
                hoverEnabled: true
                QtControls2.ToolTip.visible: hovered
                QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                QtControls2.ToolTip.text: i18n("Subtly drifts across the wallpaper with coordinated phase across multi-monitor setups. Strength is configurable under Slideshow & Effects.")
            }

            QtControls2.Label {
                Layout.fillWidth: true
                visible: reducedMotionCheck.checked
                wrapMode: Text.WordWrap
                opacity: 0.7
                text: i18n("Reduced motion is enabled, so wallpaper motion effects are paused.")
            }
        }

        ColumnLayout {
            Kirigami.FormData.label: i18n("Pause when:")
            spacing: 0

            QtControls2.CheckBox {
                text: i18n("Screen is locked")
                checked: pauseInactiveCheck.checked
                onToggled: pauseInactiveCheck.checked = checked
                hoverEnabled: true
                QtControls2.ToolTip.visible: hovered
                QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                QtControls2.ToolTip.text: i18n("Pause slideshow advances while your Plasma session is locked.")
            }

            QtControls2.CheckBox {
                text: i18n("Session is idle")
                checked: pauseIdleCheck.checked
                onToggled: pauseIdleCheck.checked = checked
                hoverEnabled: true
                QtControls2.ToolTip.visible: hovered
                QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                QtControls2.ToolTip.text: i18n("Pause slideshow advances after your computer has been idle. Configure the idle timeout under Slideshow & Effects.")
            }

            QtControls2.CheckBox {
                text: i18n("Battery is low")
                checked: pauseBatteryCheck.checked
                onToggled: pauseBatteryCheck.checked = checked
                hoverEnabled: true
                QtControls2.ToolTip.visible: hovered
                QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                QtControls2.ToolTip.text: i18n("Pause slideshow advances when battery charge drops below your configured threshold under Slideshow & Effects.")
            }

        }

        QtControls2.CheckBox {
            Kirigami.FormData.label: i18n("Lock screen:")
            text: i18n("Sync wallpaper to lock screen")
            checked: lockScreenCheck.checked
            onToggled: lockScreenCheck.checked = checked
            hoverEnabled: true
            QtControls2.ToolTip.visible: hovered
            QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
            QtControls2.ToolTip.text: i18n("Automatically copy each new desktop wallpaper to the KDE Plasma lock screen via the D-Bus helper service.")
        }

        QtControls2.TextField {
            Kirigami.FormData.label: i18n("API key:")
            Layout.fillWidth: true
            echoMode: TextInput.Password
            placeholderText: i18n("Optional — needed for NSFW and favorites")
            text: apiKeyField.text
            onTextEdited: apiKeyField.text = text
            hoverEnabled: true
            QtControls2.ToolTip.visible: hovered
            QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
            QtControls2.ToolTip.text: i18n("Your Wallhaven API key (found in Account Settings on wallhaven.cc). Required for NSFW results, favorites, and private collections. Manage KWallet storage under All settings → Account & Cache.")
        }

        QtControls2.Button {
            Kirigami.FormData.label: " "
            icon.name: "configure"
            text: i18n("Open all settings…")
            onClicked: settingsUiModeCombo.currentIndex = 1
            hoverEnabled: true
            QtControls2.ToolTip.visible: hovered
            QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
            QtControls2.ToolTip.text: i18n("Switch to the full tabbed settings view to access filters, schedules, effects, context menu, caching, and maintenance tools.")
        }

    }

    Item {
        Layout.fillWidth: true
        Layout.preferredHeight: tabBar.implicitHeight
        visible: !root.uiSimple

        QtControls2.TabBar {
            id: tabBar

            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(implicitWidth, parent.width)

            QtControls2.TabButton {
                width: implicitWidth
                text: i18n("Source")
                hoverEnabled: true
                QtControls2.ToolTip.visible: hovered
                QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                QtControls2.ToolTip.text: i18n("Choose where wallpapers come from (Wallhaven search, collections, favorites, offline playlist, or local folder), plus sorting, presets, and schedules.")
            }

            QtControls2.TabButton {
                width: implicitWidth
                text: i18n("Filters")
                hoverEnabled: true
                QtControls2.ToolTip.visible: hovered
                QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                QtControls2.ToolTip.text: i18n("Filter Wallhaven search results by category, purity, resolution, aspect ratio, color, tags, blocklists, and duplicate avoidance.")
            }

            QtControls2.TabButton {
                width: implicitWidth
                text: i18n("Slideshow & Effects")
                hoverEnabled: true
                QtControls2.ToolTip.visible: hovered
                QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                QtControls2.ToolTip.text: i18n("Configure slideshow timing, auto-pause rules, transitions, motion effects, image color adjustments, and desktop overlays.")
            }

            QtControls2.TabButton {
                width: implicitWidth
                text: i18n("Desktop")
                hoverEnabled: true
                QtControls2.ToolTip.visible: hovered
                QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                QtControls2.ToolTip.text: i18n("Configure lock screen sync, panel and system theming, desktop notifications, multi-monitor sync, external control, and Variety integration.")
            }

            QtControls2.TabButton {
                width: implicitWidth
                text: i18n("Context Menu")
                hoverEnabled: true
                QtControls2.ToolTip.visible: hovered
                QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                QtControls2.ToolTip.text: i18n("Choose which Wallhaven Ex actions appear when you right-click the desktop.")
            }

            QtControls2.TabButton {
                width: implicitWidth
                text: i18n("Account & Cache")
                hoverEnabled: true
                QtControls2.ToolTip.visible: hovered
                QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                QtControls2.ToolTip.text: i18n("Manage your Wallhaven API key (including KWallet storage), local disk cache, offline/trip modes, AI upscaling, cached files, and network retries.")
            }

            QtControls2.TabButton {
                width: implicitWidth
                text: i18n("Maintenance")
                hoverEnabled: true
                QtControls2.ToolTip.visible: hovered
                QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                QtControls2.ToolTip.text: i18n("Apply quick hardware/power profiles, browse or undo recent changes, back up or restore settings, and run diagnostics.")
            }

            QtControls2.TabButton {
                width: implicitWidth
                text: i18n("About")
                hoverEnabled: true
                QtControls2.ToolTip.visible: hovered
                QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                QtControls2.ToolTip.text: i18n("View Wallhaven Ex version, author credits, license, package info, and project links.")
            }
        }

    }

    StackLayout {
        id: tabs

        Layout.fillWidth: true
        Layout.preferredHeight: 420
        Layout.minimumHeight: 320
        Layout.bottomMargin: Kirigami.Units.smallSpacing
        visible: !root.uiSimple
        currentIndex: tabBar.currentIndex

        // Source
        QtControls2.ScrollView {
            id: sourceScroll

            contentWidth: availableWidth
            contentHeight: sourceForm.implicitHeight + root.tabBottomPadding
            clip: true

            Kirigami.FormLayout {
                id: sourceForm

                width: sourceScroll.availableWidth
                twinFormLayouts: typeof appearanceRoot !== "undefined" ? [appearanceRoot.parentLayout] : []

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Wallpaper source")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                QtControls2.ComboBox {
                    id: browseModeCombo

                    Kirigami.FormData.label: i18n("Wallpaper source:")
                    visible: rowVisible(["browse", "mode", "source", "search", "collection", "playlist", "offline", "favorites", "similar", "local", "folder"])
                    textRole: "label"
                    valueRole: "value"
                    model: [{
                        "label": i18n("Wallhaven search"),
                        "value": "search"
                    }, {
                        "label": i18n("Similar to current"),
                        "value": "similar"
                    }, {
                        "label": i18n("Collection"),
                        "value": "collection"
                    }, {
                        "label": i18n("Account favorites"),
                        "value": "favorites"
                    }, {
                        "label": i18n("Offline cache playlist"),
                        "value": "playlist"
                    }, {
                        "label": i18n("Local folder"),
                        "value": "local"
                    }]
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Choose where wallpapers come from: Wallhaven search, images similar to the current one (like:ID), a Wallhaven collection, your account favorites, cached wallpapers offline, or a local folder.")
                }

                QtControls2.Label {
                    Kirigami.FormData.label: " "
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    opacity: 0.7
                    visible: browseModeCombo.currentValue === "similar" && rowVisible(["similar", "source", "browse"])
                    text: i18n("Searches for wallpapers similar to the one currently on screen (like:ID). Start in Search or Collection mode first if the screen is empty.")
                }

                // --- Search mode ---
                RowLayout {
                    Kirigami.FormData.label: i18n("Search query:")
                    Layout.fillWidth: true
                    visible: browseModeCombo.currentValue === "search" && fieldVisible(["search", "tags", "query", "source"])

                    QtControls2.TextField {
                        id: searchTextField

                        Layout.fillWidth: true
                        placeholderText: i18n("Tags or keywords, e.g. nature +mountains -text")
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Space-separated Wallhaven tags or keywords. Prefix with + to require a tag, - to exclude it, or use id:<tagId>. Leave empty to browse all matching wallpapers.")
                    }

                    QtControls2.Button {
                        text: searchValidator.checking ? i18n("Testing…") : i18n("Test search")
                        visible: !root.uiSimple
                        enabled: !searchValidator.checking
                        onClicked: searchValidator.testSearch()
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Run a quick check against Wallhaven using your current query and filters to see how many wallpapers match.")
                    }
                }

                QtControls2.Label {
                    Kirigami.FormData.label: " "
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    opacity: 0.7
                    visible: browseModeCombo.currentValue === "search" && searchValidator.statusText !== ""
                    text: searchValidator.statusText
                }

                QtControls2.CheckBox {
                    id: wallpaperOfDayCheck

                    Kirigami.FormData.label: i18n("Wallpaper of the day:")
                    text: i18n("Use today's Wallhaven toplist")
                    visible: browseModeCombo.currentValue === "search" && fieldVisible(["toplist", "daily", "wotd", "wallpaper", "day"])
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Pull wallpapers from Wallhaven's 24-hour toplist. Overrides the Sort by and Toplist range settings below while enabled.")
                }

                // --- Favorites & Collection modes ---
                QtControls2.TextField {
                    id: collectionUserField

                    Kirigami.FormData.label: i18n("Wallhaven username:")
                    placeholderText: i18n("Username for collection or favorites")
                    visible: (browseModeCombo.currentValue === "collection" || browseModeCombo.currentValue === "favorites")
                        && rowVisible(["collection", "user", "favorites"])
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Wallhaven username whose public collections or favorites you want to browse. Leave blank to use the account linked to your API key.")
                }

                QtControls2.SpinBox {
                    id: favoritesRefreshSpin

                    Kirigami.FormData.label: i18n("Refresh favorites (min):")
                    from: 0
                    to: 1440
                    visible: browseModeCombo.currentValue === "favorites" && fieldVisible(["favorites", "refresh"])
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("How often to re-fetch your Wallhaven favorites list in minutes. Set to 0 to only refresh when reloading manually.")
                }

                QtControls2.TextField {
                    id: collectionIdField

                    Kirigami.FormData.label: i18n("Collection ID:")
                    placeholderText: i18n("Numeric collection ID")
                    visible: browseModeCombo.currentValue === "collection" && rowVisible(["collection", "id"])
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Numeric ID of the Wallhaven collection. Filled automatically when you parse a collection URL or pick one below.")
                }

                RowLayout {
                    Kirigami.FormData.label: i18n("Collection URL:")
                    Layout.fillWidth: true
                    visible: browseModeCombo.currentValue === "collection" && rowVisible(["collection", "url", "share"])

                    QtControls2.TextField {
                        id: collectionUrlField

                        Layout.fillWidth: true
                        placeholderText: i18n("https://wallhaven.cc/collections/user/12345")
                        text: root.collectionUrlFieldText
                        onTextChanged: root.collectionUrlFieldText = text
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Paste a Wallhaven collection web URL to extract the username and collection ID automatically.")
                    }

                    QtControls2.Button {
                        text: i18n("Parse URL")
                        enabled: collectionUrlField.text.trim() !== ""
                        onClicked: collectionsLoader.applyShareUrl(collectionUrlField.text.trim())
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Extract the username and collection ID from the URL and load that user's collections.")
                    }
                }

                QtControls2.Button {
                    id: loadCollectionsButton

                    Kirigami.FormData.label: " "
                    text: collectionsLoader.loading ? i18n("Loading collections…") : i18n("Load collections")
                    visible: browseModeCombo.currentValue === "collection" && rowVisible(["collection", "load", "browse"])
                    enabled: !collectionsLoader.loading
                        && (root.effectiveApiKey !== "" || collectionUserField.text.trim() !== "")
                    onClicked: collectionsLoader.refresh()
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Fetch collections from Wallhaven using your API key (your own collections) or the username entered above (public collections).")
                }

                QtControls2.TextField {
                    id: collectionFilterField

                    Kirigami.FormData.label: i18n("Filter collections:")
                    placeholderText: i18n("Filter by name, ID, or username")
                    visible: browseModeCombo.currentValue === "collection" && collectionsLoader.allEntries.length > 0
                        && rowVisible(["collection", "filter", "search", "find"])
                    onTextChanged: {
                        root.collectionSearchQuery = text.trim();
                        collectionsLoader.applyFilter();
                    }
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Narrow down the loaded collections dropdown by collection name, numeric ID, or owner username.")
                }

                QtControls2.ComboBox {
                    id: collectionPickerCombo

                    Kirigami.FormData.label: i18n("Select collection:")
                    textRole: "display"
                    visible: browseModeCombo.currentValue === "collection" && collectionsLoader.entries.length > 0
                        && rowVisible(["collection", "pick", "select"])
                    model: collectionsLoader.entries
                    onActivated: collectionsLoader.applySelection(currentIndex)
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Pick one of the loaded collections to populate the username and collection ID fields.")
                }

                QtControls2.Label {
                    Kirigami.FormData.label: " "
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    opacity: 0.7
                    visible: browseModeCombo.currentValue === "collection" && collectionsLoader.errorText !== ""
                        && rowVisible(["collection"])
                    text: collectionsLoader.errorText
                }

                QtControls2.CheckBox {
                    id: collectionRotationCheck

                    Kirigami.FormData.label: i18n("Rotate collections:")
                    text: i18n("Cycle through multiple collections")
                    visible: browseModeCombo.currentValue === "collection" && rowVisible(["collection", "rotate"])
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Step through the list of collections below on each wallpaper advance instead of staying in a single collection.")
                }

                QtControls2.TextArea {
                    id: collectionRotationField

                    Kirigami.FormData.label: i18n("Collection list:")
                    placeholderText: i18n("username/id per line (optional # label)")
                    visible: browseModeCombo.currentValue === "collection" && rowVisible(["collection", "rotate", "list"])
                    enabled: collectionRotationCheck.checked
                    text: root.collectionRotationText()
                    Binding on text {
                        when: !collectionRotationField.activeFocus
                        value: root.collectionRotationText()
                    }
                    onEditingFinished: root.persistCollectionRotation(text)
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Enter one collection per line as username/collectionId. You can optionally add # label at the end of a line as a note.")
                }

                // --- Offline playlist mode ---
                QtControls2.CheckBox {
                    id: playlistPinnedCheck
                    Kirigami.FormData.label: i18n("Pinned only:")
                    text: i18n("Only cycle pinned wallpapers")
                    visible: browseModeCombo.currentValue === "playlist" && rowVisible(["playlist", "pinned", "cache", "offline"])
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Cycles cached wallpapers with no network fetches. Enable this to play only wallpapers you pinned under Account & Cache → Cache manager.")
                }

                QtControls2.TextField {
                    id: offlineTagQueryField
                    Kirigami.FormData.label: i18n("Tag filter:")
                    placeholderText: i18n("e.g. mountains nature")
                    visible: (browseModeCombo.currentValue === "playlist" || offlineOnlyCheck.checked)
                        && rowVisible(["offline", "tag", "filter", "playlist", "cache"])
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Only cycle cached wallpapers whose stored tags contain every space-separated word entered here.")
                }

                // --- Local folder mode (sorted logically: path → order → scan options → playlists) ---
                RowLayout {
                    Kirigami.FormData.label: i18n("Folder path:")
                    Layout.fillWidth: true
                    visible: browseModeCombo.currentValue === "local" && rowVisible(["local", "folder", "path", "browse"])

                    QtControls2.TextField {
                        id: localFolderField
                        Layout.fillWidth: true
                        placeholderText: i18n("/home/you/Pictures/Wallpapers")
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Directory inside your home folder containing JPG, PNG, or WebP wallpapers. Runs completely offline with no Wallhaven requests.")
                    }

                    QtControls2.Button {
                        text: i18n("Browse…")
                        onClicked: localFolderDialog.open()
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Choose a local wallpaper folder from your file system.")
                    }
                }

                QtControls2.ComboBox {
                    id: localSortingsCombo

                    Kirigami.FormData.label: i18n("File order:")
                    visible: browseModeCombo.currentValue === "local" && rowVisible(["local", "sorting", "order"])
                    textRole: "label"
                    valueRole: "value"
                    model: [{
                        "label": i18n("Alphabetical (A–Z)"),
                        "value": "ascending"
                    }, {
                        "label": i18n("Alphabetical (Z–A)"),
                        "value": "descending"
                    }, {
                        "label": i18n("Random"),
                        "value": "random"
                    }]
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Order in which images from the local folder are shown.")
                }

                QtControls2.SpinBox {
                    id: localFolderDepthSpin
                    Kirigami.FormData.label: i18n("Subfolder depth:")
                    from: 0
                    to: 8
                    visible: browseModeCombo.currentValue === "local" && rowVisible(["local", "folder", "depth"])
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("How many subfolder levels deep to scan for images. Set to 0 to scan only the top-level folder.")
                }

                QtControls2.TextField {
                    id: localFolderExcludeField
                    Kirigami.FormData.label: i18n("Exclude folders/names:")
                    placeholderText: i18n("thumbnails, .git, Screenshots")
                    visible: browseModeCombo.currentValue === "local" && rowVisible(["local", "folder", "exclude"])
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Comma-separated folder or filename patterns to skip while scanning your local wallpaper folder.")
                }

                RowLayout {
                    Kirigami.FormData.label: i18n("Save playlist as:")
                    Layout.fillWidth: true
                    visible: browseModeCombo.currentValue === "local" && rowVisible(["local", "playlist", "folder", "save"])

                    QtControls2.TextField {
                        id: localPlaylistNameField
                        Layout.fillWidth: true
                        placeholderText: i18n("e.g. Desktop Art")
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Give the current local folder, depth, exclusions, and file order a name so you can switch back to it quickly.")
                    }

                    QtControls2.Button {
                        text: i18n("Save playlist")
                        enabled: localPlaylistNameField.text.trim() !== "" && localFolderField.text.trim() !== ""
                        onClicked: root.saveCurrentLocalPlaylist()
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Save or update this named local folder playlist.")
                    }
                }

                QtControls2.ComboBox {
                    id: localPlaylistCombo
                    Kirigami.FormData.label: i18n("Saved playlists:")
                    textRole: "name"
                    visible: browseModeCombo.currentValue === "local" && rowVisible(["local", "playlist", "folder"])
                    model: root.currentLocalPlaylists()
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Select one of your saved local folder playlists to apply or delete.")
                }

                RowLayout {
                    Kirigami.FormData.label: " "
                    visible: browseModeCombo.currentValue === "local" && rowVisible(["local", "playlist", "folder"])
                    spacing: Kirigami.Units.smallSpacing

                    QtControls2.Button {
                        text: i18n("Apply playlist")
                        enabled: localPlaylistCombo.currentIndex >= 0
                        onClicked: {
                            var entries = root.currentLocalPlaylists();
                            if (localPlaylistCombo.currentIndex < 0 || localPlaylistCombo.currentIndex >= entries.length)
                                return;
                            var pl = entries[localPlaylistCombo.currentIndex];
                            Wallhaven.applyLocalPlaylist(pl, wallpaperConfiguration);
                            localFolderField.text = pl.path || "";
                            localFolderDepthSpin.value = pl.maxDepth || 3;
                            localFolderExcludeField.text = pl.exclude || "";
                            root.setComboValue(localSortingsCombo, pl.sortings || "ascending");
                            root.setComboValue(browseModeCombo, "local");
                            localPlaylistCombo.model = root.currentLocalPlaylists();
                            importExportStatus.text = i18n("Applied local playlist \"%1\".", pl.name);
                        }
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Load the selected local playlist's folder path, depth, exclusions, and sorting.")
                    }

                    QtControls2.Button {
                        text: i18n("Delete playlist")
                        enabled: localPlaylistCombo.currentIndex >= 0
                        onClicked: {
                            var entries = root.currentLocalPlaylists().slice();
                            if (localPlaylistCombo.currentIndex < 0 || localPlaylistCombo.currentIndex >= entries.length)
                                return;
                            var name = entries[localPlaylistCombo.currentIndex].name;
                            entries.splice(localPlaylistCombo.currentIndex, 1);
                            root.persistLocalPlaylists(entries);
                            localPlaylistCombo.model = entries;
                            localPlaylistCombo.currentIndex = -1;
                            importExportStatus.text = i18n("Deleted local playlist \"%1\".", name);
                        }
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Remove the selected local playlist from saved settings (does not delete any files on disk).")
                    }
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Search sorting")
                    Kirigami.FormData.isSection: true
                    visible: root.searchFilters && root.settingsFilter === ""
                }

                QtControls2.ComboBox {
                    id: sortingsCombo

                    Kirigami.FormData.label: i18n("Sort by:")
                    textRole: "label"
                    valueRole: "value"
                    visible: root.searchFilters && rowVisible(["sort", "sorting", "api", "toplist", "random", "order"])
                    model: [{
                        "label": i18n("Random"),
                        "value": "random"
                    }, {
                        "label": i18n("Date added"),
                        "value": "date_added"
                    }, {
                        "label": i18n("Relevance"),
                        "value": "relevance"
                    }, {
                        "label": i18n("Views"),
                        "value": "views"
                    }, {
                        "label": i18n("Favorites"),
                        "value": "favorites"
                    }, {
                        "label": i18n("Toplist"),
                        "value": "toplist"
                    }]
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("How Wallhaven orders search results before picking wallpapers. Ignored while Wallpaper of the day is enabled.")
                }

                QtControls2.ComboBox {
                    id: topRangeCombo

                    Kirigami.FormData.label: i18n("Toplist range:")
                    textRole: "label"
                    valueRole: "value"
                    visible: root.searchFilters && sortingsCombo.currentValue === "toplist"
                        && rowVisible(["toplist", "range", "sorting"])
                    model: [{
                        "label": i18n("Last 24 hours"),
                        "value": "1d"
                    }, {
                        "label": i18n("Last week"),
                        "value": "1w"
                    }, {
                        "label": i18n("Last month"),
                        "value": "1M"
                    }, {
                        "label": i18n("Last 3 months"),
                        "value": "3M"
                    }, {
                        "label": i18n("Last year"),
                        "value": "1y"
                    }]
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Time window used when Sort by is set to Toplist.")
                }

                QtControls2.ComboBox {
                    id: orderCombo

                    Kirigami.FormData.label: i18n("Sort order:")
                    textRole: "label"
                    valueRole: "value"
                    visible: root.searchFilters && rowVisible(["order", "sorting", "api"])
                    model: [{
                        "label": i18n("Descending"),
                        "value": "desc"
                    }, {
                        "label": i18n("Ascending"),
                        "value": "asc"
                    }]
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Direction of sorted Wallhaven results (for example, newest/highest first with Descending, or oldest/lowest first with Ascending).")
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Saved searches & presets")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                RowLayout {
                    Kirigami.FormData.label: i18n("Quick saved search:")
                    Layout.fillWidth: true
                    visible: rowVisible(["saved", "search", "history", "quick"])

                    QtControls2.TextField {
                        id: savedSearchNameField

                        Layout.fillWidth: true
                        placeholderText: i18n("Bookmark name for current query")
                        text: root.savedSearchNameFieldText
                        onTextChanged: root.savedSearchNameFieldText = text
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Name for a lightweight bookmark storing just your search query and purity flags for quick switching from the panel widget or CLI.")
                    }

                    QtControls2.Button {
                        text: i18n("Save quick search")
                        enabled: liveWallpaper !== null
                        onClicked: {
                            if (liveWallpaper && liveWallpaper.saveCurrentAsSavedSearch)
                                liveWallpaper.saveCurrentAsSavedSearch(savedSearchNameField.text);
                        }
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Save the active search text and purity settings as a quick bookmark.")
                    }
                }

                RowLayout {
                    Kirigami.FormData.label: i18n("Preset name:")
                    Layout.fillWidth: true
                    visible: root.searchFilters && rowVisible(["preset", "presets", "save", "search"])

                    QtControls2.TextField {
                        id: presetNameField

                        Layout.fillWidth: true
                        placeholderText: i18n("e.g. Anime night")
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Name for a full search preset capturing your query, categories, purity, resolution, ratio, color, sorting, and schedules.")
                    }

                    QtControls2.Button {
                        text: i18n("Save preset")
                        enabled: presetNameField.text.trim() !== ""
                        onClicked: {
                            var name = presetNameField.text.trim();
                            if (!name)
                                return ;

                            var presets = root.currentPresets().slice();
                            var preset = Wallhaven.buildPresetFromConfig(name, root.buildCurrentConfigObject());
                            if (liveWallpaper && liveWallpaper.currentWallpaperId
                                    && liveWallpaper.currentWallpaperId !== "wallpaper")
                                preset.SampleWallpaperId = liveWallpaper.currentWallpaperId;
                            var replaced = false;
                            for (var i = 0; i < presets.length; i++) {
                                if (presets[i].name === name) {
                                    presets[i] = preset;
                                    replaced = true;
                                    break;
                                }
                            }
                            if (!replaced)
                                presets.push(preset);

                            root.persistPresets(presets);
                            var idx = -1;
                            for (var j = 0; j < presets.length; j++) {
                                if (presets[j].name === name) {
                                    idx = j;
                                    break;
                                }
                            }
                            presetCombo.currentIndex = idx;
                        }
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Save or overwrite a full search preset using all current Source and Filter settings.")
                    }
                }

                QtControls2.ComboBox {
                    id: presetCombo

                    Kirigami.FormData.label: i18n("Saved presets:")
                    textRole: "name"
                    visible: root.searchFilters && rowVisible(["preset", "presets", "saved"])
                    model: root.currentPresets()
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Choose one of your saved full search presets to apply, share, or delete.")
                }

                Flow {
                    Kirigami.FormData.label: " "
                    Layout.fillWidth: true
                    visible: root.searchFilters && rowVisible(["preset", "presets", "apply", "share", "delete"])
                    spacing: Kirigami.Units.smallSpacing

                    QtControls2.Button {
                        text: i18n("Apply preset")
                        enabled: presetCombo.currentIndex >= 0
                        onClicked: root.applySearchPreset(root.currentPresets()[presetCombo.currentIndex])
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Load the selected preset's query, filters, and sorting and refresh the wallpaper.")
                    }

                    QtControls2.Button {
                        text: i18n("Copy share URL")
                        enabled: presetCombo.currentIndex >= 0
                        onClicked: root.shareSelectedPresetUrl()
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Copy a wallhaven:// share link for the selected preset to your clipboard.")
                    }

                    QtControls2.Button {
                        text: i18n("Delete preset")
                        enabled: presetCombo.currentIndex >= 0
                        onClicked: {
                            var presets = root.currentPresets().slice();
                            presets.splice(presetCombo.currentIndex, 1);
                            root.persistPresets(presets);
                            presetCombo.currentIndex = -1;
                        }
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Remove the selected preset from your saved presets list.")
                    }
                }

                RowLayout {
                    Kirigami.FormData.label: i18n("Import from URL:")
                    Layout.fillWidth: true
                    visible: root.searchFilters && rowVisible(["preset", "presets", "import", "url"])

                    QtControls2.TextField {
                        id: presetUrlField

                        Layout.fillWidth: true
                        placeholderText: i18n("wallhaven://preset/… or https://…/preset.json")
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Accepts wallhaven:// share links or raw HTTPS JSON URLs (GitHub raw, Gist, Pastebin, etc.).")
                    }

                    QtControls2.Button {
                        text: i18n("Import")
                        enabled: presetUrlField.text.trim() !== "" && liveWallpaper !== null
                        onClicked: root.importPresetFromUrlField()
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Fetch and add the preset from the URL above into your Saved presets.")
                    }
                }

                Flow {
                    Kirigami.FormData.label: i18n("Bundled packs:")
                    Layout.fillWidth: true
                    visible: root.searchFilters && rowVisible(["preset", "presets", "import", "pack", "packs", "curated", "community"])
                    spacing: Kirigami.Units.smallSpacing

                    QtControls2.Button {
                        text: i18n("Import curated pack")
                        onClicked: root.importCuratedPresets()
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Merge all built-in curated search presets into your Saved presets list.")
                    }

                    QtControls2.Button {
                        text: i18n("Import community pack")
                        onClicked: root.importCommunityPresets()
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Merge all built-in community search presets into your Saved presets list.")
                    }
                }

                QtControls2.TextField {
                    id: presetBrowserFilterField
                    Kirigami.FormData.label: i18n("Filter bundled presets:")
                    placeholderText: i18n("Filter by name or tags…")
                    visible: root.searchFilters && rowVisible(["preset", "presets", "pack", "packs", "filter"])
                    text: root.presetBrowserFilter
                    onTextChanged: root.presetBrowserFilter = text
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Search the one-click bundled preset tiles below by title or search keywords.")
                }

                Flow {
                    Kirigami.FormData.label: " "
                    Layout.fillWidth: true
                    visible: root.searchFilters && rowVisible(["preset", "presets", "pack", "packs"])
                    spacing: Kirigami.Units.smallSpacing

                    Repeater {
                        model: {
                            var all = Wallhaven.bundledCuratedPresets().concat(Wallhaven.bundledCommunityPresets());
                            var q = String(root.presetBrowserFilter || "").trim().toLowerCase();
                            if (!q)
                                return all;
                            return all.filter(function(p) {
                                if (!p) return false;
                                var hay = [p.name || "", p.SearchText || ""].join(" ").toLowerCase();
                                return hay.indexOf(q) !== -1;
                            });
                        }

                        delegate: QtControls2.ItemDelegate {
                            width: 104
                            height: 88
                            padding: 4
                            hoverEnabled: true
                            QtControls2.ToolTip.visible: hovered
                            QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                            QtControls2.ToolTip.text: modelData.SearchText
                                ? i18n("%1 — Query: %2 (click to import)", modelData.name, modelData.SearchText)
                                : i18n("%1 (click to import into Saved presets)", modelData.name)
                            onClicked: {
                                var merged = Wallhaven.mergePresetLists(root.currentPresets(), [modelData]);
                                root.persistPresets(merged);
                                importExportStatus.text = i18n("Imported preset \"%1\".", modelData.name);
                            }

                            contentItem: Column {
                                spacing: 2
                                Item {
                                    width: 96
                                    height: 54
                                    Rectangle {
                                        anchors.fill: parent
                                        radius: 4
                                        color: Wallhaven.presetAccentColor(modelData)
                                    }
                                    Image {
                                        id: presetThumb
                                        anchors.fill: parent
                                        fillMode: Image.PreserveAspectCrop
                                        asynchronous: true
                                        source: Wallhaven.presetPreviewThumbUrl(modelData)
                                        visible: status === Image.Ready
                                    }
                                    QtControls2.Label {
                                        anchors.centerIn: parent
                                        visible: presetThumb.status !== Image.Ready
                                        color: "#ffffff"
                                        font.pointSize: 8
                                        text: (modelData.CategoryAnime ? "A" : "")
                                            + (modelData.CategoryPeople ? "P" : "")
                                            + (modelData.CategoryGeneral !== false ? "G" : "")
                                    }
                                }
                                QtControls2.Label {
                                    width: 96
                                    elide: Text.ElideRight
                                    font.pointSize: 7
                                    text: modelData.name
                                }
                            }
                        }
                    }
                }

                QtControls2.Label {
                    Kirigami.FormData.label: " "
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    opacity: 0.7
                    visible: root.searchFilters && importExportStatus.text !== ""
                    text: importExportStatus.text
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Automatic schedules")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                QtControls2.CheckBox {
                    id: timeOfDayCheck

                    Kirigami.FormData.label: i18n("Time of day:")
                    visible: advancedVisible(["time", "day", "night", "schedule"])
                    text: i18n("Use separate day and night queries")
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Switch search queries automatically by time of day (6:00 AM–8:00 PM uses Day query; otherwise Night query). Applies in Search mode only and takes precedence over Day of week.")
                }

                QtControls2.TextField {
                    id: daySearchField

                    Kirigami.FormData.label: i18n("Day query:")
                    visible: advancedVisible(["day", "search", "query", "schedule"])
                    placeholderText: i18n("6:00 AM – 8:00 PM")
                    enabled: timeOfDayCheck.checked
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Wallhaven search query used during daytime hours (6:00 AM to 8:00 PM).")
                }

                QtControls2.TextField {
                    id: nightSearchField

                    Kirigami.FormData.label: i18n("Night query:")
                    visible: advancedVisible(["night", "search", "query", "schedule"])
                    placeholderText: i18n("8:00 PM – 6:00 AM")
                    enabled: timeOfDayCheck.checked
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Wallhaven search query used during nighttime hours (8:00 PM to 6:00 AM).")
                }

                QtControls2.CheckBox {
                    id: scheduleCheck

                    Kirigami.FormData.label: i18n("Day of week:")
                    visible: advancedVisible(["week", "schedule", "day", "weekday", "weekend"])
                    text: i18n("Use separate weekday and weekend queries")
                    enabled: !timeOfDayCheck.checked
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Switch search queries between Monday–Friday and Saturday–Sunday. Applies in Search mode when Time of day is turned off.")
                }

                QtControls2.TextField {
                    id: weekdaySearchField

                    Kirigami.FormData.label: i18n("Weekday query:")
                    visible: advancedVisible(["weekday", "search", "query", "schedule"])
                    placeholderText: i18n("Mon–Fri")
                    enabled: scheduleCheck.checked && !timeOfDayCheck.checked
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Wallhaven search query used Monday through Friday.")
                }

                QtControls2.TextField {
                    id: weekendSearchField

                    Kirigami.FormData.label: i18n("Weekend query:")
                    visible: advancedVisible(["weekend", "search", "query", "schedule"])
                    placeholderText: i18n("Sat–Sun")
                    enabled: scheduleCheck.checked && !timeOfDayCheck.checked
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Wallhaven search query used Saturday and Sunday.")
                }

                QtControls2.TextArea {
                    id: timeCapsuleField

                    Kirigami.FormData.label: i18n("Date overrides:")
                    visible: advancedVisible(["time", "capsules", "capsule", "date", "schedule"])
                    placeholderText: i18n("12-25|christmas snow|Holiday — 2026-09-01|autumn forest")
                    text: root.timeCapsuleText()
                    Binding on text {
                        when: !timeCapsuleField.activeFocus
                        value: root.timeCapsuleText()
                    }
                    onEditingFinished: root.persistTimeCapsules(text)
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Auto-switch search queries on specific dates (Time capsules). One per line: date|query|optional label. Use MM-DD to repeat yearly or YYYY-MM-DD for a single date.")
                }

                QtControls2.CheckBox {
                    id: weatherReactiveCheck

                    Kirigami.FormData.label: i18n("Weather-reactive:")
                    visible: advancedVisible(["weather", "reactive", "search", "schedule"])
                    text: i18n("Bias search tags to match local weather")
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Checks local weather via the free Open-Meteo API (no key required) and adds matching mood tags like rain, snow, or storm.")
                }

                QtControls2.TextField {
                    id: weatherLocationField

                    Kirigami.FormData.label: i18n("Weather location:")
                    visible: advancedVisible(["weather", "location"])
                    placeholderText: i18n("City name, or \"lat,lon\"")
                    enabled: weatherReactiveCheck.checked
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Enter a city name or latitude,longitude pair. Geocoded once via Open-Meteo and cached locally.")
                }
            }

        }

        // Filters
        QtControls2.ScrollView {
            id: filtersScroll

            contentWidth: availableWidth
            contentHeight: filtersForm.implicitHeight + root.tabBottomPadding
            clip: true

            Kirigami.FormLayout {
                id: filtersForm

                width: filtersScroll.availableWidth
                twinFormLayouts: typeof appearanceRoot !== "undefined" ? [appearanceRoot.parentLayout] : []

                Kirigami.InlineMessage {
                    Layout.fillWidth: true
                    visible: !root.searchFilters && !root.uiSimple
                    type: Kirigami.MessageType.Information
                    text: i18n("Category, purity, resolution, ratio, color, tag, and blacklist filters apply to Wallhaven search mode only. Collections and favorites use the collection API as-is.")
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Categories & purity")
                    Kirigami.FormData.isSection: true
                    visible: root.searchFilters && root.settingsFilter === ""
                }

                RowLayout {
                    Kirigami.FormData.label: i18n("Categories:")
                    visible: root.searchFilters && rowVisible(["category", "categories", "general", "anime", "people", "filter"])
                    spacing: Kirigami.Units.largeSpacing

                    QtControls2.CheckBox {
                        id: generalCheck

                        text: i18n("General")
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Include Wallhaven's General category (landscapes, photography, digital art, sci-fi, abstract, etc.).")
                    }

                    QtControls2.CheckBox {
                        id: animeCheck

                        text: i18n("Anime")
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Include Wallhaven's Anime and manga artwork category.")
                    }

                    QtControls2.CheckBox {
                        id: peopleCheck

                        text: i18n("People")
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Include Wallhaven's People category (portraits, cosplay, and photography featuring people).")
                    }
                }

                RowLayout {
                    Kirigami.FormData.label: i18n("Purity:")
                    visible: root.searchFilters && rowVisible(["purity", "sfw", "sketchy", "nsfw", "filter"])
                    spacing: Kirigami.Units.largeSpacing

                    QtControls2.CheckBox {
                        id: sfwCheck

                        text: i18n("SFW")
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Include Safe For Work wallpapers.")
                    }

                    QtControls2.CheckBox {
                        id: sketchyCheck

                        text: i18n("Sketchy")
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Include suggestive or mildly mature (Sketchy) wallpapers.")
                    }

                    QtControls2.CheckBox {
                        id: nsfwCheck

                        text: i18n("NSFW")
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Include Not Safe For Work wallpapers. Requires a valid Wallhaven API key configured under Account & Cache.")
                    }
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Resolution, aspect ratio & format")
                    Kirigami.FormData.isSection: true
                    visible: root.searchFilters && root.settingsFilter === ""
                }

                QtControls2.TextField {
                    id: minWidthField

                    Kirigami.FormData.label: i18n("Minimum width (px):")
                    placeholderText: i18n("Blank = screen width")
                    visible: root.searchFilters && rowVisible(["min", "width", "resolution"])
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Minimum wallpaper width in pixels. Leave blank to automatically match your current screen width.")
                }

                QtControls2.TextField {
                    id: minHeightField

                    Kirigami.FormData.label: i18n("Minimum height (px):")
                    placeholderText: i18n("Blank = screen height")
                    visible: root.searchFilters && rowVisible(["min", "height", "resolution"])
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Minimum wallpaper height in pixels. Leave blank to automatically match your current screen height.")
                }

                QtControls2.TextField {
                    id: resolutionsField

                    Kirigami.FormData.label: i18n("Exact resolutions:")
                    placeholderText: i18n("e.g. 1920x1080,2560x1440")
                    visible: root.searchFilters && rowVisible(["exact", "resolution", "resolutions"])
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Comma-separated list of exact WxH dimensions to match (for example: 2560x1440,3840x2160). Overrides minimum width and height when set.")
                }

                QtControls2.ComboBox {
                    id: ratioCombo

                    Kirigami.FormData.label: i18n("Aspect ratio:")
                    textRole: "label"
                    valueRole: "value"
                    visible: root.searchFilters && rowVisible(["ratio", "aspect", "resolution"])
                    model: [{
                        "label": i18n("All landscape"),
                        "value": "landscape"
                    }, {
                        "label": "16×9",
                        "value": "16x9"
                    }, {
                        "label": i18n("21×9 (Ultrawide)"),
                        "value": "21x9"
                    }, {
                        "label": i18n("32×9 (Super-ultrawide)"),
                        "value": "32x9"
                    }, {
                        "label": i18n("All portrait"),
                        "value": "portrait"
                    }, {
                        "label": "9×16",
                        "value": "9x16"
                    }]
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Restrict search results to wallpapers matching a specific screen aspect ratio or orientation.")
                }

                QtControls2.ComboBox {
                    id: fileTypeCombo

                    Kirigami.FormData.label: i18n("Image format:")
                    textRole: "label"
                    valueRole: "value"
                    visible: root.searchFilters && rowVisible(["file", "type", "format", "jpg", "png", "webp"])
                    model: [{
                        "label": i18n("Any"),
                        "value": ""
                    }, {
                        "label": "JPEG",
                        "value": "jpg"
                    }, {
                        "label": "PNG",
                        "value": "png"
                    }, {
                        "label": "WebP",
                        "value": "webp"
                    }]
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Optionally restrict search results to a single image file format.")
                }

                QtControls2.ComboBox {
                    id: colorCombo

                    Kirigami.FormData.label: i18n("Color filter:")
                    textRole: "label"
                    valueRole: "value"
                    visible: root.searchFilters && rowVisible(["color", "filter", "theme"])
                    model: [{
                        "label": i18n("Any"),
                        "value": ""
                    }, {
                        "label": i18n("System color scheme"),
                        "value": "system"
                    }, {
                        "label": i18n("Red"),
                        "value": "660000"
                    }, {
                        "label": i18n("Dark Red"),
                        "value": "990000"
                    }, {
                        "label": i18n("Bright Red"),
                        "value": "cc0000"
                    }, {
                        "label": i18n("Pink Red"),
                        "value": "cc3333"
                    }, {
                        "label": i18n("Pink"),
                        "value": "ea4c88"
                    }, {
                        "label": i18n("Purple"),
                        "value": "993399"
                    }, {
                        "label": i18n("Dark Purple"),
                        "value": "663399"
                    }, {
                        "label": i18n("Blue Purple"),
                        "value": "333399"
                    }, {
                        "label": i18n("Blue"),
                        "value": "0066cc"
                    }, {
                        "label": i18n("Cyan Blue"),
                        "value": "0099cc"
                    }, {
                        "label": i18n("Teal"),
                        "value": "66cccc"
                    }, {
                        "label": i18n("Green"),
                        "value": "77cc33"
                    }, {
                        "label": i18n("Dark Green"),
                        "value": "669900"
                    }, {
                        "label": i18n("Forest"),
                        "value": "336600"
                    }, {
                        "label": i18n("Olive"),
                        "value": "666600"
                    }, {
                        "label": i18n("Yellow Green"),
                        "value": "999900"
                    }, {
                        "label": i18n("Yellow"),
                        "value": "cccc33"
                    }, {
                        "label": i18n("Bright Yellow"),
                        "value": "ffff00"
                    }, {
                        "label": i18n("Gold"),
                        "value": "ffcc33"
                    }, {
                        "label": i18n("Orange"),
                        "value": "ff9900"
                    }, {
                        "label": i18n("Dark Orange"),
                        "value": "ff6600"
                    }, {
                        "label": i18n("Brown"),
                        "value": "cc6633"
                    }, {
                        "label": i18n("Tan"),
                        "value": "996633"
                    }, {
                        "label": i18n("Dark Brown"),
                        "value": "663300"
                    }, {
                        "label": i18n("Black"),
                        "value": "000000"
                    }, {
                        "label": i18n("Gray"),
                        "value": "999999"
                    }, {
                        "label": i18n("Light Gray"),
                        "value": "cccccc"
                    }, {
                        "label": i18n("White"),
                        "value": "ffffff"
                    }, {
                        "label": i18n("Slate"),
                        "value": "424153"
                    }]
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Filter results by dominant color on Wallhaven, or select System color scheme to match your Plasma accent color.")
                }

                QtControls2.CheckBox {
                    id: smartColorCheck

                    Kirigami.FormData.label: i18n("Smart color match:")
                    visible: advancedVisible(["smart", "color", "search"])
                    text: i18n("Match next search to current wallpaper palette")
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Automatically sets the Wallhaven color filter from the current wallpaper's palette to create smooth color transitions across changes.")
                }

                QtControls2.CheckBox {
                    id: preferSharpMatchesCheck

                    Kirigami.FormData.label: i18n("Sharpness:")
                    visible: rowVisible(["sharpness", "sharp", "image", "quality", "resolution"])
                    text: i18n("Prefer wallpapers matching screen size and aspect ratio")
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Biases random picks toward images that fit your monitor's resolution and aspect ratio cleanly without heavy upscaling or cropping.")
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Tags & blocklists")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                QtControls2.TextField {
                    id: tagFavoritesField

                    Kirigami.FormData.label: i18n("Boosted tags:")
                    placeholderText: i18n("Comma-separated tags to favor in search")
                    visible: root.searchFilters && rowVisible(["tag", "tags", "favorite", "favorites", "boosted"])
                    text: root.favoriteTagsText()
                    Binding on text {
                        when: !tagFavoritesField.activeFocus
                        value: root.favoriteTagsText()
                    }
                    onEditingFinished: root.persistFavoriteTags(text)
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Comma-separated tags that are prioritized when selecting wallpapers from search results.")
                }

                QtControls2.TextField {
                    id: tagBlocklistField

                    Kirigami.FormData.label: i18n("Excluded tags:")
                    placeholderText: i18n("Comma-separated tags to exclude, e.g. text, watermark")
                    visible: root.searchFilters && rowVisible(["tag", "tags", "blocklist", "excluded", "exclude"])
                    text: root.tagBlocklistText()
                    Binding on text {
                        when: !tagBlocklistField.activeFocus
                        value: root.tagBlocklistText()
                    }
                    onEditingFinished: root.persistTagBlocklist(text)
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Comma-separated tags to filter out of Wallhaven search results automatically.")
                }

                QtControls2.CheckBox {
                    id: blacklistCheck

                    Kirigami.FormData.label: i18n("Account blacklist:")
                    text: i18n("Apply Wallhaven account tag blacklist")
                    visible: root.searchFilters && rowVisible(["blacklist", "account", "blocklist", "tag"])
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Respects the tag blacklist configured in your Wallhaven account settings. Requires Search mode and a valid API key.")
                }

                RowLayout {
                    Kirigami.FormData.label: i18n("Blocked wallpapers:")
                    Layout.fillWidth: true
                    visible: advancedVisible(["blocked", "ids", "clear", "blocklist"])
                    spacing: Kirigami.Units.smallSpacing

                    QtControls2.Label {
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                        opacity: 0.75
                        text: wallpaperConfiguration ? i18n("%1 blocked wallpaper(s)", Wallhaven.parseBlockedIds(wallpaperConfiguration.BlockedIdsJson || "[]").length) : i18n("Apply Wallhaven Ex as the wallpaper type to manage the blocklist.")
                    }

                    QtControls2.Button {
                        text: i18n("Clear blocklist")
                        enabled: liveWallpaper !== null
                        onClicked: {
                            if (liveWallpaper && liveWallpaper.clearBlockedIds)
                                liveWallpaper.clearBlockedIds();

                        }
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Unblock all wallpapers previously hidden with the desktop right-click 'Block This Wallpaper' action.")
                    }
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Duplicate avoidance")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                QtControls2.CheckBox {
                    id: dedupCheck

                    Kirigami.FormData.label: i18n("Avoid repeats:")
                    visible: rowVisible(["duplicates", "duplicate", "repeats", "seen"])
                    text: i18n("Skip recently shown wallpapers")
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Remembers up to 2,000 recently shown wallpaper IDs across restarts so the same wallpapers do not repeat right away.")
                }

                RowLayout {
                    Kirigami.FormData.label: i18n("Seen history:")
                    Layout.fillWidth: true
                    visible: rowVisible(["seen", "history", "clear", "duplicates", "repeats"])
                    spacing: Kirigami.Units.smallSpacing

                    QtControls2.Label {
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                        opacity: 0.75
                        text: liveWallpaper
                            ? i18n("%1 wallpaper ID(s) remembered", liveWallpaper.seenIdsCount || 0)
                            : i18n("Apply Wallhaven Ex as the wallpaper type to see the count.")
                    }

                    QtControls2.Button {
                        text: i18n("Clear seen history")
                        enabled: liveWallpaper !== null && (liveWallpaper.seenIdsCount || 0) > 0
                        onClicked: {
                            if (liveWallpaper && liveWallpaper.clearSeenHistory)
                                liveWallpaper.clearSeenHistory();
                        }
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Forget remembered wallpaper IDs so previously viewed wallpapers can appear in searches again.")
                    }
                }
            }

        }

        // Slideshow & Effects
        QtControls2.ScrollView {
            id: slideshowScroll

            contentWidth: availableWidth
            contentHeight: slideshowForm.implicitHeight + root.tabBottomPadding
            clip: true

            Kirigami.FormLayout {
                id: slideshowForm

                width: slideshowScroll.availableWidth
                twinFormLayouts: typeof appearanceRoot !== "undefined" ? [appearanceRoot.parentLayout] : []

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Schedule & timing")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                QtControls2.SpinBox {
                    id: intervalSpin

                    Kirigami.FormData.label: i18n("Change interval (min):")
                    visible: rowVisible(["interval", "min", "slideshow", "timing"])
                    from: 0
                    to: 10080
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Base time in minutes between automatic wallpaper changes. Set to 0 for manual changes only.")
                }

                QtControls2.CheckBox {
                    id: slideshowPausedCheck

                    Kirigami.FormData.label: i18n("Pause slideshow:")
                    visible: rowVisible(["pause", "slideshow"])
                    text: i18n("Pause automatic wallpaper changes")
                    enabled: intervalSpin.value > 0 || dayIntervalSpin.value > 0 || nightIntervalSpin.value > 0
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Temporarily suspend automatic slideshow advances without clearing your interval. You can also toggle pause from the desktop right-click menu.")
                }

                QtControls2.SpinBox {
                    id: jitterSpin

                    Kirigami.FormData.label: i18n("Timing randomness (%):")
                    visible: advancedVisible(["interval", "jitter", "randomness", "slideshow"])
                    from: 0
                    to: 50
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Adds up to ±% random variation to each slideshow interval so wallpaper changes feel less mechanical. Set to 0 for exact timing.")
                }

                QtControls2.SpinBox {
                    id: dayIntervalSpin

                    Kirigami.FormData.label: i18n("Day interval (min):")
                    visible: advancedVisible(["day", "interval", "min", "slideshow"])
                    from: 0
                    to: 10080
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Overrides Change interval during daytime hours (6:00 AM–8:00 PM) when set above 0.")
                }

                QtControls2.SpinBox {
                    id: nightIntervalSpin

                    Kirigami.FormData.label: i18n("Night interval (min):")
                    visible: advancedVisible(["night", "interval", "min", "slideshow"])
                    from: 0
                    to: 10080
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Overrides Change interval during nighttime hours (8:00 PM–6:00 AM) when set above 0.")
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Auto-pause rules")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                QtControls2.CheckBox {
                    id: pauseInactiveCheck

                    Kirigami.FormData.label: i18n("When screen is locked:")
                    visible: advancedVisible(["screen", "lock", "pause"])
                    text: i18n("Pause slideshow while locked")
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Stops advancing wallpapers while your Plasma screen locker is active.")
                }

                QtControls2.CheckBox {
                    id: pauseIdleCheck

                    Kirigami.FormData.label: i18n("When session is idle:")
                    visible: advancedVisible(["idle", "pause"])
                    text: i18n("Pause slideshow after inactivity")
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Pauses automatic changes once no mouse or keyboard input has occurred for the Idle timeout duration below.")
                }

                QtControls2.SpinBox {
                    id: idlePauseMinutesSpin

                    Kirigami.FormData.label: i18n("Idle timeout (min):")
                    visible: advancedVisible(["idle", "threshold", "timeout", "min"])
                    from: 1
                    to: 120
                    enabled: pauseIdleCheck.checked
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Minutes of desktop inactivity before the slideshow automatically pauses.")
                }

                QtControls2.CheckBox {
                    id: pauseBatteryCheck

                    Kirigami.FormData.label: i18n("On low battery:")
                    visible: advancedVisible(["battery", "pause"])
                    text: i18n("Pause slideshow when battery is low")
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Conserves battery power by pausing wallpaper advances when running on battery below the threshold below.")
                }

                QtControls2.SpinBox {
                    id: batteryThresholdSpin

                    Kirigami.FormData.label: i18n("Low battery threshold (%):")
                    visible: advancedVisible(["battery", "threshold"])
                    from: 5
                    to: 80
                    enabled: pauseBatteryCheck.checked
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Battery percentage at or below which automatic wallpaper changes are paused.")
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Transitions & motion")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                QtControls2.ComboBox {
                    id: transitionCombo

                    Kirigami.FormData.label: i18n("Transition style:")
                    visible: advancedVisible(["transition", "effects"])
                    textRole: "label"
                    valueRole: "value"
                    model: [{
                        "label": i18n("Crossfade"),
                        "value": "crossfade"
                    }, {
                        "label": i18n("Fade through black"),
                        "value": "fadeblack"
                    }, {
                        "label": i18n("Slide"),
                        "value": "slide"
                    }, {
                        "label": i18n("Zoom"),
                        "value": "zoom"
                    }, {
                        "label": i18n("Random"),
                        "value": "random"
                    }, {
                        "label": i18n("Instant"),
                        "value": "instant"
                    }]
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Visual transition animation played when switching from one wallpaper to the next.")
                }

                QtControls2.SpinBox {
                    id: crossfadeSpin

                    Kirigami.FormData.label: i18n("Transition duration (ms):")
                    visible: advancedVisible(["crossfade", "transition", "duration", "ms"])
                    from: 0
                    to: 3000
                    stepSize: 100
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Length of the transition animation in milliseconds. Set to 0 for instant switches.")
                }

                QtControls2.CheckBox {
                    id: reducedMotionCheck

                    Kirigami.FormData.label: i18n("Reduced motion:")
                    visible: rowVisible(["reduced", "motion", "accessibility", "a11y", "effects"])
                    text: i18n("Disable all continuous wallpaper motion")
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Master accessibility and battery-saving override that pauses both Ken Burns and Parallax motion without losing their settings.")
                }

                QtControls2.CheckBox {
                    id: kenBurnsCheck

                    Kirigami.FormData.label: i18n("Ken Burns effect:")
                    visible: advancedVisible(["ken", "burns", "motion", "effects"])
                    text: i18n("Slow pan and zoom")
                    enabled: !reducedMotionCheck.checked
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Gently pans and zooms the active wallpaper. Unlocks Ken Burns speed and Music-reactive motion below.")
                }

                QtControls2.SpinBox {
                    id: kenBurnsSpeedSpin

                    Kirigami.FormData.label: i18n("Ken Burns speed:")
                    visible: advancedVisible(["ken", "burns", "speed", "motion"])
                    from: 1
                    to: 100
                    enabled: kenBurnsCheck.checked && !reducedMotionCheck.checked
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Animation pace for the Ken Burns pan and zoom (1 = very slow and subtle, 100 = fastest).")
                }

                QtControls2.CheckBox {
                    id: musicReactiveCheck

                    Kirigami.FormData.label: i18n("Music-reactive motion:")
                    visible: advancedVisible(["music", "reactive", "pacing", "motion"])
                    text: i18n("Speed up Ken Burns while music plays (MPRIS)")
                    enabled: kenBurnsCheck.checked && !reducedMotionCheck.checked
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Detects active MPRIS media players and boosts Ken Burns motion speed while audio is playing. Requires Ken Burns enabled above.")
                }

                QtControls2.SpinBox {
                    id: musicReactiveIntensitySpin

                    Kirigami.FormData.label: i18n("Music reactivity (%):")
                    visible: advancedVisible(["music", "reactivity", "motion"])
                    from: 0
                    to: 100
                    enabled: musicReactiveCheck.checked && kenBurnsCheck.checked && !reducedMotionCheck.checked
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("How strongly active music playback accelerates Ken Burns movement.")
                }

                QtControls2.CheckBox {
                    id: parallaxCheck

                    Kirigami.FormData.label: i18n("Parallax pan:")
                    visible: advancedVisible(["parallax", "motion", "effects"])
                    text: i18n("Slowly pan across the wallpaper")
                    enabled: !reducedMotionCheck.checked
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Applies a subtle continuous drift across the wallpaper with coordinated phase across multi-monitor setups.")
                }

                QtControls2.SpinBox {
                    id: parallaxStrengthSpin

                    Kirigami.FormData.label: i18n("Parallax strength:")
                    visible: advancedVisible(["parallax", "strength", "motion"])
                    from: 0
                    to: 100
                    enabled: parallaxCheck.checked && !reducedMotionCheck.checked
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Amplitude of the parallax drift and overscan scale (higher values pan farther across the image).")
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Image quality & adjustments")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                QtControls2.ComboBox {
                    id: qualityCombo

                    Kirigami.FormData.label: i18n("Download quality:")
                    visible: advancedVisible(["image", "quality", "download", "size"])
                    textRole: "label"
                    valueRole: "value"
                    model: [{
                        "label": i18n("Thumbnail (low bandwidth)"),
                        "value": "small"
                    }, {
                        "label": i18n("Standard (full resolution)"),
                        "value": "large"
                    }, {
                        "label": i18n("Original (uncompressed source)"),
                        "value": "original"
                    }]
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Choose between fast low-bandwidth thumbnails and full-resolution downloads. Loaded images are automatically decoded near your screen size to keep RAM/VRAM usage low.")
                }

                QtControls2.CheckBox {
                    id: imageEnhanceCheck

                    Kirigami.FormData.label: i18n("Color adjustments:")
                    visible: advancedVisible(["image", "enhance", "adjustments", "color", "effects"])
                    text: i18n("Adjust brightness, contrast, and saturation")
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Apply live GPU color adjustments to the desktop wallpaper without modifying cached image files on disk.")
                }

                QtControls2.SpinBox {
                    id: enhanceBrightnessSpin

                    Kirigami.FormData.label: i18n("Brightness:")
                    visible: advancedVisible(["brightness", "enhance", "adjustments"])
                    from: -100
                    to: 100
                    stepSize: 5
                    enabled: imageEnhanceCheck.checked
                    textFromValue: function(value) { return value + "%"; }
                    valueFromText: function(text) { return parseInt(text, 10) || 0; }
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Adjust wallpaper brightness (-100% to +100%). 0% leaves brightness unchanged.")
                }

                QtControls2.SpinBox {
                    id: enhanceContrastSpin

                    Kirigami.FormData.label: i18n("Contrast:")
                    visible: advancedVisible(["contrast", "enhance", "adjustments"])
                    from: -100
                    to: 100
                    stepSize: 5
                    enabled: imageEnhanceCheck.checked
                    textFromValue: function(value) { return value + "%"; }
                    valueFromText: function(text) { return parseInt(text, 10) || 0; }
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Adjust wallpaper contrast (-100% to +100%). 0% leaves contrast unchanged.")
                }

                QtControls2.SpinBox {
                    id: enhanceSaturationSpin

                    Kirigami.FormData.label: i18n("Saturation:")
                    visible: advancedVisible(["saturation", "enhance", "adjustments"])
                    from: -100
                    to: 300
                    stepSize: 5
                    enabled: imageEnhanceCheck.checked
                    textFromValue: function(value) { return value + "%"; }
                    valueFromText: function(text) { return parseInt(text, 10) || 0; }
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Adjust color intensity (-100% grayscale to +300% vivid). 0% leaves saturation unchanged.")
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Desktop overlays")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                QtControls2.CheckBox {
                    id: attributionCheck

                    Kirigami.FormData.label: i18n("Wallpaper info overlay:")
                    visible: advancedVisible(["attribution", "overlay", "overlays", "info"])
                    text: i18n("Show wallpaper ID and source on desktop")
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Displays a subtle corner badge showing the active Wallhaven wallpaper ID, resolution, and source info.")
                }

                QtControls2.ComboBox {
                    id: attributionCornerCombo

                    Kirigami.FormData.label: i18n("Overlay position:")
                    visible: advancedVisible(["attribution", "corner", "overlay", "overlays"])
                    textRole: "label"
                    valueRole: "value"
                    enabled: attributionCheck.checked
                    model: [{
                        "label": i18n("Bottom left"),
                        "value": "bottom-left"
                    }, {
                        "label": i18n("Bottom right"),
                        "value": "bottom-right"
                    }, {
                        "label": i18n("Top left"),
                        "value": "top-left"
                    }, {
                        "label": i18n("Top right"),
                        "value": "top-right"
                    }]
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Screen corner where the wallpaper info overlay appears.")
                }

                QtControls2.SpinBox {
                    id: attributionHideSpin

                    Kirigami.FormData.label: i18n("Auto-hide delay (sec):")
                    visible: advancedVisible(["auto", "hide", "sec", "attribution", "overlay"])
                    from: 0
                    to: 120
                    enabled: attributionCheck.checked
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Seconds after a wallpaper loads before the info overlay hides automatically. Set to 0 to keep it visible.")
                }

                QtControls2.SpinBox {
                    id: attributionScaleSpin

                    Kirigami.FormData.label: i18n("Overlay font scale (%):")
                    visible: advancedVisible(["font", "scale", "attribution", "overlay"])
                    from: 70
                    to: 150
                    enabled: attributionCheck.checked
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Text size multiplier for the wallpaper info overlay (70%–150%).")
                }

                QtControls2.CheckBox {
                    id: statusBannerCheck

                    Kirigami.FormData.label: i18n("Status banner:")
                    visible: advancedVisible(["desktop", "banner", "status", "overlay", "overlays"])
                    text: i18n("Show brief status messages on the desktop")
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Shows temporary feedback banners directly on the wallpaper (such as copying tags, blocking an image, or switching to offline cache).")
                }
            }

        }

        // Desktop
        QtControls2.ScrollView {
            id: desktopScroll

            contentWidth: availableWidth
            contentHeight: desktopForm.implicitHeight + root.tabBottomPadding
            clip: true

            Kirigami.FormLayout {
                id: desktopForm

                width: desktopScroll.availableWidth
                twinFormLayouts: typeof appearanceRoot !== "undefined" ? [appearanceRoot.parentLayout] : []

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Lock screen")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                QtControls2.CheckBox {
                    id: lockScreenCheck

                    Kirigami.FormData.label: i18n("Lock screen sync:")
                    visible: advancedVisible(["lock", "screen", "mirror", "sync"])
                    text: i18n("Mirror current wallpaper to the lock screen")
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Copies each new wallpaper to the KDE Plasma lock screen via the D-Bus service. One screen with this enabled feeds all monitors; motion and color effects stay desktop-only. Enable Disk cache for full-resolution lock images.")
                }

                QtControls2.Label {
                    id: lockScreenStatusLabel
                    Kirigami.FormData.label: i18n("Sync status:")
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    opacity: 0.8
                    visible: lockScreenCheck.checked && advancedVisible(["lock", "screen", "status", "sync"])
                    text: {
                        if (!liveWallpaper)
                            return i18n("Apply Wallhaven Ex as the wallpaper type to see sync status.");
                        if (!liveWallpaper.lockScreenLastSyncAt)
                            return i18n("Not synced yet this session.");
                        var ok = liveWallpaper.lockScreenLastSyncOk;
                        var when = liveWallpaper.lockScreenLastSyncAt;
                        var path = liveWallpaper.lockScreenLastSyncPath || "";
                        return ok
                            ? i18n("Last sync OK at %1 — %2", when, path)
                            : i18n("Last sync failed at %1", when);
                    }
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Panel & system theming")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                QtControls2.CheckBox {
                    id: panelTintCheck

                    Kirigami.FormData.label: i18n("Panel tint export:")
                    visible: advancedVisible(["panel", "tint", "hint", "theme"])
                    text: i18n("Export dominant wallpaper color for external tools")
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Writes the active wallpaper's dominant color and blur hint into wallhaven-panel-tint.json in the cache folder for scripts or external theming tools.")
                }

                QtControls2.SpinBox {
                    id: panelBlurStrengthSpin

                    Kirigami.FormData.label: i18n("Panel blur hint (%):")
                    visible: advancedVisible(["panel", "blur", "hint", "theme"])
                    from: 0
                    to: 100
                    enabled: panelTintCheck.checked
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Blur strength value written into the panel tint JSON for external tools. Native Plasma panel blur is configured in System Settings.")
                }

                QtControls2.CheckBox {
                    id: autoPanelAccentCheck

                    Kirigami.FormData.label: i18n("Auto Plasma accent:")
                    visible: advancedVisible(["auto", "panel", "accent", "theme"])
                    text: i18n("Apply wallpaper accent color via plasma-apply-colors")
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Automatically updates your KDE Plasma accent color from each new wallpaper when plasma-apply-colors is available.")
                }

                QtControls2.CheckBox {
                    id: systemThemeSyncCheck

                    Kirigami.FormData.label: i18n("GTK & global theme sync:")
                    visible: advancedVisible(["system", "theme", "sync", "gtk", "accent"])
                    text: i18n("Also push wallpaper accent to GTK apps and kdeglobals")
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Extends accent color syncing beyond Plasma panels to GTK applications and global kdeglobals accent entries.")
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Notifications")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                QtControls2.CheckBox {
                    id: notifyRefreshCheck

                    Kirigami.FormData.label: i18n("On wallpaper change:")
                    visible: advancedVisible(["refresh", "notify", "notifications"])
                    text: i18n("Show desktop notification on new wallpaper")
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Sends a Plasma notification whenever the wallpaper changes to a new image.")
                }

                QtControls2.CheckBox {
                    id: notifyErrorCheck

                    Kirigami.FormData.label: i18n("On errors & warnings:")
                    visible: advancedVisible(["errors", "notify", "notifications"])
                    text: i18n("Show desktop notification for errors and warnings")
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Sends a Plasma notification if a network fetch, API key check, or disk operation fails.")
                }

                QtControls2.CheckBox {
                    id: notifyActionsCheck

                    Kirigami.FormData.label: i18n("Interactive buttons:")
                    visible: advancedVisible(["notify", "notifications", "actions", "next", "pause"])
                    text: i18n("Include Next, Pause, and Open buttons in notifications")
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Adds clickable Next Wallpaper, Pause Slideshow, and Open in Browser action buttons to Wallhaven Ex notifications.")
                }

                QtControls2.CheckBox {
                    id: achievementsCheck

                    Kirigami.FormData.label: i18n("View milestones:")
                    visible: advancedVisible(["milestone", "toasts", "achievement", "streak", "notifications"])
                    text: i18n("Notify on view-count milestones and daily streaks")
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Shows celebratory toast notifications when you reach wallpaper view milestones or consecutive daily streaks.")
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Multi-monitor sync")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                QtControls2.CheckBox {
                    id: syncAdvanceCheck

                    Kirigami.FormData.label: i18n("Sync wallpaper advances:")
                    visible: advancedVisible(["sync", "advance", "monitor", "monitors"])
                    text: i18n("Advance monitors in the same group together")
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("When one monitor switches wallpapers, all other monitors sharing the same Sync group name advance at the same time.")
                }

                RowLayout {
                    Kirigami.FormData.label: i18n("Sync group name:")
                    Layout.fillWidth: true
                    visible: advancedVisible(["sync", "group", "screen", "monitor", "monitors"])

                    QtControls2.TextField {
                        id: syncGroupField

                        Layout.fillWidth: true
                        placeholderText: i18n("default")
                        enabled: syncAdvanceCheck.checked
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Group identifier shared by monitors that should advance together. Give each screen a unique group name to keep searches independent.")
                    }

                    QtControls2.Button {
                        text: i18n("Use screen name")
                        enabled: liveWallpaper !== null
                        onClicked: {
                            if (liveWallpaper && liveWallpaper.useScreenNameAsSyncGroup)
                                liveWallpaper.useScreenNameAsSyncGroup();
                        }
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Set this monitor's Sync group name to its hardware output name (for example DP-1 or HDMI-A-1) to isolate it from other screens.")
                    }
                }

                QtControls2.CheckBox {
                    id: syncProfilesCheck

                    Kirigami.FormData.label: i18n("Per-group profiles:")
                    visible: advancedVisible(["sync", "profiles", "profile", "monitor", "monitors"])
                    text: i18n("Remember search settings per sync group")
                    enabled: syncAdvanceCheck.checked
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Stores and restores separate search settings for each Sync group name so different monitors can keep distinct themes.")
                }

                QtControls2.Button {
                    Kirigami.FormData.label: " "
                    visible: advancedVisible(["save", "profile", "sync", "monitor"])
                    text: i18n("Save group profile")
                    enabled: liveWallpaper !== null && syncProfilesCheck.checked
                    onClicked: {
                        if (liveWallpaper && liveWallpaper.saveSyncProfileForCurrentGroup)
                            liveWallpaper.saveSyncProfileForCurrentGroup();
                    }
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Save this screen's current search settings as the profile for the Sync group name above.")
                }

                QtControls2.Label {
                    Kirigami.FormData.label: i18n("Current monitor:")
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    visible: advancedVisible(["sync", "search", "monitor", "monitors", "screen"])
                    text: {
                        var screen = liveWallpaper ? (liveWallpaper.diskCacheNamespace || "") : "";
                        var group = syncGroupField.text || "default";
                        var search = (searchTextField.text || "").trim() || i18n("(empty)");
                        return screen
                            ? i18n("Screen %1 · group %2 · “%3”", screen, group, search)
                            : i18n("Group %1 · “%2”", group, search);
                    }
                }

                Flow {
                    Kirigami.FormData.label: i18n("Monitor tools:")
                    Layout.fillWidth: true
                    visible: advancedVisible(["copy", "search", "monitor", "monitors", "map", "sync"])
                    spacing: Kirigami.Units.smallSpacing

                    QtControls2.Button {
                        text: i18n("Copy search to other screens")
                        enabled: liveWallpaper !== null
                        onClicked: {
                            if (liveWallpaper && liveWallpaper.copySearchToOtherScreens)
                                liveWallpaper.copySearchToOtherScreens();
                        }
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Send this monitor's current search query to every other connected screen running Wallhaven Ex.")
                    }

                    QtControls2.Button {
                        text: i18n("Refresh monitor map")
                        enabled: liveWallpaper !== null
                        onClicked: {
                            if (liveWallpaper && liveWallpaper.refreshMonitorTrustMap)
                                liveWallpaper.refreshMonitorTrustMap();
                        }
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Query the D-Bus helper to display all active monitors, their sync groups, and their current searches.")
                    }
                }

                QtControls2.Label {
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    opacity: 0.85
                    visible: advancedVisible(["monitor", "monitors", "map", "sync"])
                        && !!(liveWallpaper && liveWallpaper.monitorTrustMapText)
                    text: liveWallpaper ? (liveWallpaper.monitorTrustMapText || "") : ""
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("External control & shortcuts")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                QtControls2.CheckBox {
                    id: controlBusCheck

                    Kirigami.FormData.label: i18n("External control:")
                    visible: advancedVisible(["control", "bus", "external", "dbus"])
                    text: i18n("Allow commands from CLI, D-Bus, and panel widget")
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Lets tools/wallhaven-ctl.sh, D-Bus (tools/wallhaven-dbus.py), and the Wallhaven Control panel widget trigger wallpaper changes, searches, and pause/resume.")
                }

                QtControls2.Label {
                    Kirigami.FormData.label: i18n("Global shortcuts:")
                    visible: advancedVisible(["keyboard", "shortcuts", "shortcut"])
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    opacity: 0.8
                    text: i18n("Install Meta+Ctrl+Alt+arrow shortcuts with: ./dev-helper.sh install-shortcuts")
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Variety integration")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                QtControls2.CheckBox {
                    id: varietyCheck

                    Kirigami.FormData.label: i18n("Export metadata:")
                    visible: advancedVisible(["variety", "metadata"])
                    text: i18n("Write current wallpaper JSON for external tools")
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Exports active wallpaper metadata (ID, source URL, tags, and path) to wallhaven-variety.json in the cache directory.")
                }

                QtControls2.TextField {
                    id: varietyFolderField

                    Kirigami.FormData.label: i18n("Variety folder:")
                    visible: advancedVisible(["variety", "folder"])
                    placeholderText: i18n("Optional path for Variety integration")
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Optional directory where Variety looks for wallpapers. Required if you enable the current wallpaper symlink below.")
                }

                QtControls2.CheckBox {
                    id: varietySymlinkCheck

                    Kirigami.FormData.label: i18n("Current wallpaper symlink:")
                    visible: advancedVisible(["variety", "symlink"])
                    text: i18n("Link active wallpaper as wallhaven-current.jpg")
                    enabled: varietyFolderField.text !== ""
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Maintains a wallhaven-current.jpg symlink inside the Variety folder pointing to the cached active wallpaper.")
                }

                Flow {
                    Kirigami.FormData.label: i18n("Import Variety search:")
                    Layout.fillWidth: true
                    visible: advancedVisible(["variety", "bridge", "search", "import"])
                    spacing: Kirigami.Units.smallSpacing

                    QtControls2.Button {
                        text: i18n("Preview search")
                        enabled: liveWallpaper !== null
                        onClicked: {
                            if (liveWallpaper && liveWallpaper.previewVarietySearch) {
                                liveWallpaper.previewVarietySearch(function(search) {
                                    root.varietyPreviewSearch = search || i18n("(none found)");
                                });
                            }
                        }
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Read your local Variety configuration and preview the Wallhaven search query it would import.")
                    }

                    QtControls2.Button {
                        text: i18n("Apply to Wallhaven Ex")
                        enabled: liveWallpaper !== null
                        onClicked: {
                            if (liveWallpaper && liveWallpaper.applyVarietySearch)
                                liveWallpaper.applyVarietySearch();

                        }
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Copy your Variety Wallhaven search settings directly into Wallhaven Ex.")
                    }
                }

                QtControls2.Label {
                    Kirigami.FormData.label: i18n("Variety preview:")
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    opacity: 0.7
                    visible: root.varietyPreviewSearch !== "" && advancedVisible(["variety", "bridge", "preview"])
                    text: root.varietyPreviewSearch.indexOf("(") === 0
                        ? root.varietyPreviewSearch
                        : i18n("Would apply search: %1", root.varietyPreviewSearch)
                }

                QtControls2.CheckBox {
                    id: varietyWatchCheck

                    Kirigami.FormData.label: i18n("Watch Variety config:")
                    visible: advancedVisible(["variety", "watch"])
                    text: i18n("Automatically follow Variety config changes")
                    enabled: liveWallpaper !== null && root.dbusServiceOnline
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Monitors Variety's configuration file via the D-Bus service and updates your Wallhaven Ex search automatically whenever Variety changes.")
                }
            }

        }

        // Context Menu
        QtControls2.ScrollView {
            id: contextMenuScroll

            contentWidth: availableWidth
            contentHeight: contextMenuForm.implicitHeight + root.tabBottomPadding
            clip: true

            Kirigami.FormLayout {
                id: contextMenuForm

                width: contextMenuScroll.availableWidth
                twinFormLayouts: typeof appearanceRoot !== "undefined" ? [appearanceRoot.parentLayout] : []

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Desktop right-click menu")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                ColumnLayout {
                    Kirigami.FormData.label: i18n("Primary actions:")
                    Layout.fillWidth: true
                    spacing: 0

                    QtControls2.CheckBox {
                        id: contextMenuReloadCheck

                        visible: rowVisible(["context", "menu", "actions", "reload", "refresh"])
                        text: i18n("Reload wallpaper")
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Show 'Reload Wallpaper' in the desktop right-click menu to fetch a fresh batch matching your current settings.")
                    }

                    QtControls2.CheckBox {
                        id: contextMenuNextCheck

                        visible: rowVisible(["context", "menu", "actions", "next"])
                        text: i18n("Next wallpaper")
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Show 'Next Wallpaper' in the desktop right-click menu to advance immediately to the next wallpaper.")
                    }

                    QtControls2.CheckBox {
                        id: contextMenuPreviousCheck

                        visible: rowVisible(["context", "menu", "actions", "previous"])
                        text: i18n("Previous wallpaper")
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Show 'Previous Wallpaper' in the desktop right-click menu to step back to the previously displayed wallpaper.")
                    }

                    QtControls2.CheckBox {
                        id: contextMenuPauseResumeCheck

                        visible: rowVisible(["context", "menu", "actions", "pause", "resume", "slideshow"])
                        text: i18n("Pause / Resume slideshow")
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Show 'Pause Slideshow' / 'Resume Slideshow' in the desktop right-click menu to toggle automatic changes.")
                    }

                    QtControls2.CheckBox {
                        id: contextMenuFavoriteCheck

                        visible: rowVisible(["context", "menu", "actions", "favorite", "favorites"])
                        text: i18n("Favorite on Wallhaven")
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Show 'Favorite on Wallhaven…' in the desktop right-click menu to open the current wallpaper so you can favorite it.")
                    }

                    QtControls2.CheckBox {
                        id: contextMenuBlockCheck

                        visible: rowVisible(["context", "menu", "actions", "block", "blocklist"])
                        text: i18n("Block this wallpaper")
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Show 'Block This Wallpaper' in the desktop right-click menu to skip the current wallpaper permanently and advance.")
                    }

                    QtControls2.CheckBox {
                        id: contextMenuOpenInBrowserCheck

                        visible: rowVisible(["context", "menu", "actions", "open", "browser"])
                        text: i18n("Open in browser")
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Show 'Open in Browser' in the desktop right-click menu to open the active wallpaper's Wallhaven page.")
                    }

                    QtControls2.CheckBox {
                        id: contextMenuSaveCheck

                        visible: rowVisible(["context", "menu", "actions", "save"])
                        text: i18n("Save wallpaper…")
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Show 'Save Wallpaper…' in the desktop right-click menu to save a copy of the active wallpaper to disk.")
                    }
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Additional actions")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                ColumnLayout {
                    Kirigami.FormData.label: i18n("Optional actions:")
                    Layout.fillWidth: true
                    spacing: 0

                    QtControls2.CheckBox {
                        id: contextMenuSimilarCheck

                        visible: rowVisible(["context", "menu", "actions", "similar"])
                        text: i18n("Similar wallpapers")
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Show 'Similar Wallpapers' in the desktop right-click menu to search Wallhaven for images visually similar to the current one.")
                    }

                    QtControls2.CheckBox {
                        id: contextMenuWallpaperInfoCheck

                        visible: rowVisible(["context", "menu", "actions", "info", "details"])
                        text: i18n("Wallpaper info")
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Show 'Wallpaper Info' in the desktop right-click menu to open the copyable Wallpaper Details window.")
                    }

                    QtControls2.CheckBox {
                        id: contextMenuCopyIdCheck

                        visible: rowVisible(["context", "menu", "actions", "copy", "id"])
                        text: i18n("Copy wallpaper ID")
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Show 'Copy Wallpaper ID' in the desktop right-click menu to copy the active Wallhaven ID to the clipboard.")
                    }

                    QtControls2.CheckBox {
                        id: contextMenuCopyTagsCheck

                        visible: rowVisible(["context", "menu", "actions", "copy", "tags"])
                        text: i18n("Copy tags")
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Show 'Copy Tags' in the desktop right-click menu to copy the current wallpaper's Wallhaven tags to the clipboard.")
                    }

                    QtControls2.CheckBox {
                        id: contextMenuCopyUrlCheck

                        visible: rowVisible(["context", "menu", "actions", "copy", "url"])
                        text: i18n("Copy page URL")
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Show 'Copy Page URL' in the desktop right-click menu to copy the active wallpaper's wallhaven.cc link.")
                    }
                }
            }

        }

        // Account & Cache
        QtControls2.ScrollView {
            id: storageScroll

            contentWidth: availableWidth
            contentHeight: storageForm.implicitHeight + root.tabBottomPadding
            clip: true

            Kirigami.FormLayout {
                id: storageForm

                width: storageScroll.availableWidth
                twinFormLayouts: typeof appearanceRoot !== "undefined" ? [appearanceRoot.parentLayout] : []

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Wallhaven account")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                QtControls2.TextField {
                    id: apiKeyField

                    Kirigami.FormData.label: i18n("API key:")
                    visible: rowVisible(["api", "key", "account"])
                    placeholderText: i18n("Optional — required for NSFW and favorites")
                    echoMode: TextInput.Password
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Your Wallhaven API key from wallhaven.cc/settings/account. Required for NSFW results, favorites, private collections, and your account tag blacklist.")
                }

                QtControls2.Label {
                    Kirigami.FormData.label: " "
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    opacity: 0.75
                    visible: rowVisible(["api", "key", "account"])
                    text: liveWallpaper && liveWallpaper.apiKeyDisplayHint
                        ? liveWallpaper.apiKeyDisplayHint
                        : i18n("Apply Wallhaven Ex as the wallpaper type to see live key status.")
                }

                Flow {
                    Kirigami.FormData.label: i18n("Key actions:")
                    Layout.fillWidth: true
                    visible: !root.uiSimple && rowVisible(["validate", "key", "api", "clear", "account"])
                    spacing: Kirigami.Units.smallSpacing

                    QtControls2.Button {
                        text: apiKeyValidator.checking ? i18n("Checking…") : i18n("Test API key")
                        enabled: root.effectiveApiKey !== "" && !apiKeyValidator.checking
                        onClicked: apiKeyValidator.validate()
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Verify that the typed or KWallet-stored API key is accepted by wallhaven.cc.")
                    }

                    QtControls2.Button {
                        text: i18n("Clear API key")
                        enabled: apiKeyField.text !== "" || (liveWallpaper && liveWallpaper.clearApiKey)
                        onClicked: {
                            apiKeyField.text = "";
                            // The wallpaper stops loading the key from KWallet too;
                            // keep this dialog's checkbox from turning that back on.
                            kwalletCheck.checked = false;
                            if (liveWallpaper && liveWallpaper.clearApiKey)
                                liveWallpaper.clearApiKey(false);
                        }
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Clear the API key field and disable automatic KWallet loading for this screen.")
                    }
                }

                QtControls2.Label {
                    Kirigami.FormData.label: " "
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    opacity: 0.7
                    visible: apiKeyValidator.statusText !== ""
                    text: apiKeyValidator.statusText
                }

                QtControls2.CheckBox {
                    id: kwalletCheck

                    Kirigami.FormData.label: i18n("KWallet storage:")
                    text: i18n("Load API key from KWallet on startup (recommended)")
                    visible: !root.uiSimple && rowVisible(["kwallet", "wallet", "api", "key", "secret", "security", "account"])
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Reads your API key securely from KDE Wallet (folder org.uhax.wallhavenex, entry apikey) at startup instead of storing it in plain text.")
                }

                QtControls2.Button {
                    Kirigami.FormData.label: " "
                    text: i18n("Move key to KWallet")
                    visible: !root.uiSimple && rowVisible(["kwallet", "wallet", "api", "key", "secret", "security", "account"])
                    enabled: liveWallpaper !== null && apiKeyField.text.trim() !== ""
                    onClicked: {
                        if (!liveWallpaper || !liveWallpaper.saveApiKeyToKWallet)
                            return ;

                        liveWallpaper.saveApiKeyToKWallet(apiKeyField.text.trim(), function(ok) {
                            // The dialog may be gone by the time KWallet answers.
                            if (!ok || !apiKeyField)
                                return ;

                            // Now held by the wallet only: do not let Apply
                            // write it back into the settings file.
                            apiKeyField.text = "";
                            kwalletCheck.checked = true;
                        });
                    }
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Saves the typed API key into KWallet (folder org.uhax.wallhavenex, entry apikey) and removes it from the plain-text wallpaper config file.")
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Disk cache")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                QtControls2.CheckBox {
                    id: diskCacheCheck

                    Kirigami.FormData.label: i18n("Enable disk cache:")
                    visible: advancedVisible(["disk", "cache"])
                    text: i18n("Cache downloaded wallpapers locally")
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Stores recent wallpapers on disk per monitor namespace so offline playback, instant reloads, and lock screen sync work smoothly. Oldest unpinned entries are evicted first.")
                }

                QtControls2.SpinBox {
                    id: diskCacheSlotsSpin

                    Kirigami.FormData.label: i18n("Max cached wallpapers:")
                    visible: advancedVisible(["max", "cache", "slots"])
                    from: 5
                    to: 200
                    enabled: diskCacheCheck.checked
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Maximum number of wallpapers kept in this monitor's disk cache (5–200). Pinned entries are preserved when pruning.")
                }

                QtControls2.SpinBox {
                    id: diskCacheMaxMbSpin

                    Kirigami.FormData.label: i18n("Max cache size (MB):")
                    visible: advancedVisible(["max", "cache", "mb", "quota", "size"])
                    from: 0
                    to: 10240
                    enabled: diskCacheCheck.checked
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Optional disk space cap in megabytes. Set to 0 for no size limit (Max cached wallpapers still applies). Oldest unpinned entries are pruned first.")
                }

                QtControls2.CheckBox {
                    id: cacheDownloadOriginalCheck

                    Kirigami.FormData.label: i18n("Download originals:")
                    visible: advancedVisible(["cache", "original", "file"])
                    text: i18n("Cache full-resolution original files (requires curl)")
                    enabled: diskCacheCheck.checked
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Uses curl via the D-Bus service to store Wallhaven's uncompressed original image file in the disk cache instead of the decoded screen copy.")
                }

                QtControls2.CheckBox {
                    id: adaptivePreloadCheck

                    Kirigami.FormData.label: i18n("Adaptive preload:")
                    visible: advancedVisible(["adaptive", "preload", "cache"])
                    text: i18n("Preload upcoming wallpapers (reduced when offline or metered)")
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Fetches upcoming wallpapers in the background for smoother transitions and scales back automatically on offline or metered connections.")
                }

                QtControls2.SpinBox {
                    id: preloadCountSpin

                    Kirigami.FormData.label: i18n("Preload count:")
                    visible: advancedVisible(["preload", "count", "cache"])
                    from: 0
                    to: 4
                    enabled: adaptivePreloadCheck.checked
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Number of upcoming wallpapers to preload ahead of the next slideshow advance (0–4).")
                }

                QtControls2.Label {
                    Kirigami.FormData.label: i18n("Cache status:")
                    visible: advancedVisible(["cache", "status", "monitor"])
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    opacity: 0.75
                    text: liveWallpaper
                        ? i18n("%1 cached wallpaper(s) in namespace “%2”", liveWallpaper.diskCacheEntryCount, liveWallpaper.diskCacheNamespace || "default")
                        : i18n("Apply Wallhaven Ex as the wallpaper type to see cache stats.")
                }

                Flow {
                    Kirigami.FormData.label: i18n("Cache actions:")
                    Layout.fillWidth: true
                    visible: advancedVisible(["clear", "prune", "cache"])
                    spacing: Kirigami.Units.smallSpacing

                    QtControls2.Button {
                        text: i18n("Prune unpinned")
                        enabled: liveWallpaper !== null && diskCacheCheck.checked
                        onClicked: {
                            if (liveWallpaper && liveWallpaper.pruneUnpinnedCache)
                                liveWallpaper.pruneUnpinnedCache(diskCacheSlotsSpin.value);
                        }
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Remove the oldest unpinned cached wallpapers exceeding your Max cached wallpapers limit.")
                    }

                    QtControls2.Button {
                        text: i18n("Clear cache")
                        enabled: liveWallpaper !== null && diskCacheCheck.checked
                        onClicked: {
                            if (liveWallpaper && liveWallpaper.clearDiskCache) {
                                liveWallpaper.clearDiskCache();
                                root.refreshCacheModel();
                            }
                        }
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Delete cached wallpaper files for this monitor namespace from disk.")
                    }
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Offline & trip mode")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                QtControls2.CheckBox {
                    id: offlineCacheCheck

                    Kirigami.FormData.label: i18n("Offline fallback:")
                    visible: advancedVisible(["offline", "fallback", "cache"])
                    text: i18n("Use cached wallpapers if the network fails")
                    enabled: diskCacheCheck.checked
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Automatically falls back to cycling locally cached wallpapers whenever Wallhaven is unreachable or rate-limited.")
                }

                QtControls2.CheckBox {
                    id: offlineOnlyCheck

                    Kirigami.FormData.label: i18n("Offline-only mode:")
                    visible: advancedVisible(["offline", "only", "cache"])
                    text: i18n("Never connect to Wallhaven; cycle cache only")
                    enabled: diskCacheCheck.checked
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Disables all network requests to Wallhaven and serves wallpapers strictly from your local disk cache.")
                }

                QtControls2.CheckBox {
                    id: meteredCacheCheck

                    Kirigami.FormData.label: i18n("Metered connections:")
                    visible: advancedVisible(["metered", "network", "cache"])
                    text: i18n("Use cache only on metered or cellular networks")
                    enabled: diskCacheCheck.checked
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Pauses online Wallhaven downloads and serves from the disk cache whenever NetworkManager reports a metered or cellular connection.")
                }

                QtControls2.CheckBox {
                    id: smartOfflineCheck
                    Kirigami.FormData.label: i18n("Smart offline selection:")
                    text: i18n("Prefer pinned and higher-resolution cached wallpapers")
                    visible: (browseModeCombo.currentValue === "playlist" || offlineOnlyCheck.checked || root.uiSimple === false)
                        && rowVisible(["smart", "offline", "playlist", "cache"])
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Scores cached wallpapers when offline or in Offline cache playlist mode to favor pinned entries and images that match your monitor resolution.")
                }

                QtControls2.CheckBox {
                    id: smartOfflineDayCheck
                    Kirigami.FormData.label: i18n("Day/night offline matching:")
                    text: i18n("Match cached tags to day and night search keywords")
                    visible: smartOfflineCheck.visible && smartOfflineCheck.checked
                        && rowVisible(["smart", "offline", "day", "night", "playlist", "cache"])
                    enabled: smartOfflineCheck.checked
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Biases offline picks toward cached wallpapers whose stored tags match your Day query or Night query depending on the time of day.")
                }

                QtControls2.SpinBox {
                    id: cacheWarmCountSpin

                    Kirigami.FormData.label: i18n("Warm target count:")
                    visible: advancedVisible(["warm", "cache", "prefetch", "trip"])
                    from: 1
                    to: 48
                    enabled: diskCacheCheck.checked
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Number of matching wallpapers to prefetch when clicking Warm cache now or Start 24h trip mode (1–48).")
                }

                Flow {
                    Kirigami.FormData.label: i18n("Cache warming:")
                    Layout.fillWidth: true
                    visible: advancedVisible(["warm", "cache", "cancel"])
                    spacing: Kirigami.Units.smallSpacing

                    QtControls2.Button {
                        text: i18n("Warm cache now")
                        enabled: liveWallpaper !== null && diskCacheCheck.checked
                            && !(liveWallpaper && liveWallpaper._warmActive)
                        onClicked: {
                            if (liveWallpaper && liveWallpaper.warmDiskCache)
                                liveWallpaper.warmDiskCache(cacheWarmCountSpin.value);
                        }
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Pre-download up to the Warm target count of matching wallpapers into your local disk cache right now.")
                    }

                    QtControls2.Button {
                        text: i18n("Cancel warm")
                        enabled: liveWallpaper !== null && !!(liveWallpaper && liveWallpaper._warmActive)
                        onClicked: {
                            if (liveWallpaper && liveWallpaper.cancelWarmCache)
                                liveWallpaper.cancelWarmCache();
                        }
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Stop an in-progress cache warming batch.")
                    }
                }

                QtControls2.Label {
                    Kirigami.FormData.label: i18n("Warm progress:")
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    visible: advancedVisible(["warm", "cache", "progress"])
                        && !!(liveWallpaper && liveWallpaper._warmActive)
                    text: liveWallpaper
                        ? i18n("Warming… %1 / %2", liveWallpaper._warmDone || 0, liveWallpaper._warmTarget || 0)
                        : ""
                }

                Flow {
                    Kirigami.FormData.label: i18n("Trip mode (24h):")
                    Layout.fillWidth: true
                    visible: rowVisible(["trip", "offline", "travel", "warm"])
                    spacing: Kirigami.Units.smallSpacing

                    QtControls2.Button {
                        text: i18n("Start 24h trip mode")
                        enabled: liveWallpaper !== null
                        onClicked: {
                            if (liveWallpaper && liveWallpaper.enterTripModeWithWarm)
                                liveWallpaper.enterTripModeWithWarm(24, cacheWarmCountSpin.value);
                        }
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Warms the cache up to your Warm target count, then stays offline (cache-only) for 24 hours—ideal for flights or travel.")
                    }

                    QtControls2.Button {
                        text: i18n("End trip mode")
                        enabled: liveWallpaper !== null
                        onClicked: {
                            if (liveWallpaper && liveWallpaper.clearTripMode)
                                liveWallpaper.clearTripMode(true);
                        }
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Exit trip mode early and resume normal online wallpaper fetching.")
                    }
                }

                QtControls2.Label {
                    Kirigami.FormData.label: i18n("Trip cache fill:")
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    opacity: 0.75
                    visible: rowVisible(["trip", "offline", "travel", "cache", "fill"])
                    text: {
                        if (!liveWallpaper)
                            return i18n("Apply Wallhaven Ex as the wallpaper type to see cache fill.");
                        var count = liveWallpaper.diskCacheEntryCount || 0;
                        var target = cacheWarmCountSpin.value || 0;
                        var pct = target > 0 ? Math.min(100, Math.round((count / target) * 100)) : (count > 0 ? 100 : 0);
                        return i18n("Cache fill toward target: %1% (%2 / %3)", pct, count, target);
                    }
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("AI upscaling")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                QtControls2.CheckBox {
                    id: upscaleCheck

                    Kirigami.FormData.label: i18n("Upscale low-res wallpapers:")
                    visible: advancedVisible(["upscale", "upscaler", "low", "res"])
                    text: i18n("Use Real-ESRGAN for wallpapers smaller than your screen")
                    enabled: diskCacheCheck.checked
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Requires Disk cache enabled above, the D-Bus service running, and realesrgan-ncnn-vulkan installed on your PATH. Falls back to normal scaling otherwise.")
                }

                QtControls2.Label {
                    Kirigami.FormData.label: i18n("Upscaler status:")
                    wrapMode: Text.WordWrap
                    opacity: 0.75
                    visible: upscaleCheck.checked && advancedVisible(["upscale", "upscaler", "status"])
                    text: {
                        if (liveWallpaper === null)
                            return i18n("Apply Wallhaven Ex as the wallpaper type to check.");
                        if (!root.dbusServiceOnline)
                            return i18n("D-Bus service offline; cannot check.");
                        if (!root.upscalerStatusKnown)
                            return i18n("Checking…");
                        return root.upscalerAvailable
                            ? i18n("realesrgan-ncnn-vulkan detected.")
                            : i18n("Not found on PATH; using plain scaling. Install: github.com/xinntao/Real-ESRGAN/releases");
                    }
                }

                QtControls2.Button {
                    Kirigami.FormData.label: " "
                    visible: advancedVisible(["re", "upscale", "upscaler"])
                    text: i18n("Re-upscale cached wallpapers")
                    enabled: liveWallpaper !== null && upscaleCheck.checked && diskCacheCheck.checked
                    onClicked: {
                        if (liveWallpaper && liveWallpaper.reupscaleCachedWallpapers)
                            liveWallpaper.reupscaleCachedWallpapers();
                    }
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Runs Real-ESRGAN on already cached wallpapers whose recorded native resolution is smaller than your screen. Older entries without recorded dimensions are skipped until re-cached.")
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Cache manager")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                RowLayout {
                    Kirigami.FormData.label: i18n("Filter cache:")
                    Layout.fillWidth: true
                    visible: advancedVisible(["cache", "filter", "tag", "refresh", "list"])

                    QtControls2.TextField {
                        id: cacheBrowserFilterField
                        Layout.fillWidth: true
                        placeholderText: i18n("Filter by ID, tag, or category…")
                        text: root.cacheBrowserFilter
                        onTextChanged: {
                            root.cacheBrowserFilter = text;
                            root.refreshCacheModel();
                        }
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Filter the cached wallpaper list below by Wallhaven ID, custom/stored tags, or category.")
                    }

                    QtControls2.Button {
                        text: i18n("Refresh")
                        onClicked: root.refreshCacheModel()
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Reload the list of locally cached wallpapers from the active wallpaper instance.")
                    }
                }

                QtControls2.CheckBox {
                    id: cacheBrowserPinnedCheck
                    Kirigami.FormData.label: i18n("Pinned only:")
                    text: i18n("Show only pinned wallpapers")
                    visible: advancedVisible(["cache", "pinned", "pin", "filter"])
                    checked: root.cacheBrowserPinnedOnly
                    onCheckedChanged: {
                        root.cacheBrowserPinnedOnly = checked;
                        root.refreshCacheModel();
                    }
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Limit the cache manager list below to wallpapers you have pinned.")
                }

                ListView {
                    id: cacheList

                    Kirigami.FormData.label: i18n("Cached entries:")
                    visible: advancedVisible(["cache", "cached", "pin", "unpin", "evict"])
                    Layout.preferredWidth: parent.width
                    Layout.preferredHeight: Math.min(240, cacheModel.count * 52)
                    clip: true
                    model: cacheModel

                    delegate: RowLayout {
                        width: cacheList.width
                        spacing: Kirigami.Units.smallSpacing

                        Image {
                            Layout.preferredWidth: 64
                            Layout.preferredHeight: 40
                            fillMode: Image.PreserveAspectCrop
                            source: model.thumbUrl
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0
                            QtControls2.Label {
                                Layout.fillWidth: true
                                text: "#" + model.id + (model.pinned ? " ★" : "")
                                    + (model.category ? (" · " + model.category) : "")
                            }
                            QtControls2.TextField {
                                Layout.fillWidth: true
                                text: model.tags || ""
                                placeholderText: i18n("tags")
                                font.pointSize: 8
                                onEditingFinished: {
                                    if (liveWallpaper && liveWallpaper.setCacheEntryTags)
                                        liveWallpaper.setCacheEntryTags(model.id, text);
                                }
                                hoverEnabled: true
                                QtControls2.ToolTip.visible: hovered
                                QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                                QtControls2.ToolTip.text: i18n("Edit stored tags for #%1 (used by Offline tag filter and Day/night offline matching). Press Enter to save.", model.id)
                            }
                        }

                        QtControls2.Button {
                            text: model.pinned ? i18n("Unpin") : i18n("Pin")
                            onClicked: {
                                if (!liveWallpaper)
                                    return ;

                                if (model.pinned)
                                    liveWallpaper.unpinCacheId(model.id);
                                else
                                    liveWallpaper.pinCacheId(model.id);
                                root.refreshCacheModel();
                            }
                            hoverEnabled: true
                            QtControls2.ToolTip.visible: hovered
                            QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                            QtControls2.ToolTip.text: model.pinned
                                ? i18n("Unpin #%1 so it can be evicted automatically when the cache fills up.", model.id)
                                : i18n("Pin #%1 to protect it from automatic cache pruning and include it in Pinned-only playlists.", model.id)
                        }

                        QtControls2.Button {
                            text: i18n("Evict")
                            enabled: !model.pinned && liveWallpaper !== null
                            onClicked: {
                                liveWallpaper.evictCacheId(model.id);
                                root.refreshCacheModel();
                            }
                            hoverEnabled: true
                            QtControls2.ToolTip.visible: hovered
                            QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                            QtControls2.ToolTip.text: i18n("Remove wallpaper #%1 from the local disk cache.", model.id)
                        }

                    }

                }

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Network & retries")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                QtControls2.SpinBox {
                    id: requestTimeoutSpin

                    Kirigami.FormData.label: i18n("Request timeout (sec):")
                    visible: advancedVisible(["request", "timeout", "sec", "network"])
                    from: 5
                    to: 120
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Maximum seconds to wait for a single Wallhaven HTTP request before timing out.")
                }

                QtControls2.SpinBox {
                    id: retryDelaySpin

                    Kirigami.FormData.label: i18n("Initial retry delay (sec):")
                    visible: advancedVisible(["retry", "delay", "sec", "network"])
                    from: 1
                    to: 300
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Base wait time before retrying a failed request. Subsequent retries use exponential backoff up to Max retry attempts.")
                }

                QtControls2.SpinBox {
                    id: retryAttemptsSpin

                    Kirigami.FormData.label: i18n("Max retry attempts:")
                    visible: advancedVisible(["max", "retry", "attempts", "network"])
                    from: 1
                    to: 20
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Maximum number of consecutive retry attempts before falling back to cache or pausing fetches.")
                }
            }

        }

        // Maintenance
        QtControls2.ScrollView {
            id: maintenanceScroll

            contentWidth: availableWidth
            contentHeight: maintenanceForm.implicitHeight + root.tabBottomPadding
            clip: true

            Kirigami.FormLayout {
                id: maintenanceForm

                width: maintenanceScroll.availableWidth
                twinFormLayouts: typeof appearanceRoot !== "undefined" ? [appearanceRoot.parentLayout] : []

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Quick profiles")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                Flow {
                    Kirigami.FormData.label: i18n("Apply preset profile:")
                    Layout.fillWidth: true
                    visible: advancedVisible(["laptop", "desktop", "offline", "mode", "profile"])
                    spacing: Kirigami.Units.smallSpacing

                    QtControls2.Button {
                        text: i18n("Laptop (power-saving)")
                        enabled: liveWallpaper !== null
                        onClicked: {
                            if (liveWallpaper && liveWallpaper.applyLaptopMode)
                                liveWallpaper.applyLaptopMode();
                        }
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Enables metered cache-only, low-battery pause, and idle pause, and turns off Ken Burns, parallax, AI upscaling, and original downloads.")
                    }

                    QtControls2.Button {
                        text: i18n("Desktop (high quality)")
                        enabled: liveWallpaper !== null
                        onClicked: {
                            if (liveWallpaper && liveWallpaper.applyDesktopMode)
                                liveWallpaper.applyDesktopMode();
                        }
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Configures full-resolution downloads, adaptive preloading, and desktop-friendly slideshow behavior without battery-saving restrictions.")
                    }

                    QtControls2.Button {
                        text: i18n("Offline (cache-only)")
                        enabled: liveWallpaper !== null
                        onClicked: {
                            if (liveWallpaper && liveWallpaper.applyOfflineMode)
                                liveWallpaper.applyOfflineMode();
                        }
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Switches immediately to disk-cache-only playback with smart offline selection and zero network requests.")
                    }
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("History & undo")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                QtControls2.Button {
                    Kirigami.FormData.label: i18n("Undo change:")
                    visible: rowVisible(["undo", "settings", "history"])
                    text: i18n("Undo last settings change")
                    enabled: liveWallpaper !== null
                    onClicked: {
                        if (liveWallpaper && liveWallpaper.undoLastSettingsChange)
                            liveWallpaper.undoLastSettingsChange();
                    }
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Restore the snapshot saved immediately before the last profile, saved search, purity, or trip mode change.")
                }

                ColumnLayout {
                    Kirigami.FormData.label: i18n("Recent wallpapers:")
                    visible: advancedVisible(["history", "recent", "gallery"])
                    Layout.fillWidth: true
                    spacing: Kirigami.Units.smallSpacing

                    QtControls2.Label {
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                        opacity: 0.7
                        visible: historyModel.count === 0
                        text: liveWallpaper === null
                            ? i18n("Apply Wallhaven Ex as the wallpaper type to see recent wallpapers.")
                            : i18n("No recent wallpapers yet. They appear here as the slideshow advances.")
                    }

                    Flow {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing
                        visible: historyModel.count > 0

                        Repeater {
                            model: historyModel

                            delegate: Item {
                                width: 88
                                height: 56

                                MouseArea {
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    QtControls2.ToolTip.visible: containsMouse
                                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                                    QtControls2.ToolTip.text: i18n("Wallpaper #%1 — click to show on desktop", model.id)
                                    onClicked: {
                                        if (liveWallpaper && liveWallpaper.showHistoryWallpaper)
                                            liveWallpaper.showHistoryWallpaper(model.id);

                                    }
                                }

                                Image {
                                    anchors.fill: parent
                                    fillMode: Image.PreserveAspectCrop
                                    asynchronous: true
                                    source: model.thumbUrl
                                }

                            }

                        }

                    }

                }

                Flow {
                    Kirigami.FormData.label: " "
                    Layout.fillWidth: true
                    visible: advancedVisible(["refresh", "clear", "history", "gallery"])
                    spacing: Kirigami.Units.smallSpacing

                    QtControls2.Button {
                        text: i18n("Refresh history")
                        onClicked: root.refreshHistoryModel()
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Reload the recent wallpaper thumbnails gallery.")
                    }

                    QtControls2.Button {
                        text: i18n("Clear history")
                        enabled: liveWallpaper !== null
                        onClicked: {
                            if (liveWallpaper && liveWallpaper.clearWallpaperHistory) {
                                liveWallpaper.clearWallpaperHistory();
                                root.refreshHistoryModel();
                            }
                        }
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Clear the recent wallpapers thumbnail history (does not remove cached files).")
                    }
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Backup & restore")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                QtControls2.CheckBox {
                    id: scrubSecretsCheck

                    Kirigami.FormData.label: i18n("Export privacy:")
                    visible: !root.uiSimple && rowVisible(["scrub", "secret", "export", "privacy", "api", "backup"])
                    text: i18n("Omit API key from exports and bug reports (recommended)")
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Strips your Wallhaven API key whenever you copy settings, export a backup file, or generate a bug report bundle.")
                }

                Flow {
                    Kirigami.FormData.label: i18n("Settings backup:")
                    Layout.fillWidth: true
                    visible: advancedVisible(["export", "import", "file", "backup", "restore"])
                    spacing: Kirigami.Units.smallSpacing

                    QtControls2.Button {
                        text: i18n("Copy JSON")
                        onClicked: root.exportSettingsToClipboard()
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Copy all exportable Wallhaven Ex settings to your clipboard as formatted JSON.")
                    }

                    QtControls2.Button {
                        text: i18n("Export to file…")
                        enabled: liveWallpaper !== null
                        onClicked: exportSettingsDialog.open()
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Save a JSON backup of your Wallhaven Ex settings to disk.")
                    }

                    QtControls2.Button {
                        text: i18n("Import from file…")
                        onClicked: importSettingsDialog.open()
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Restore Wallhaven Ex settings from a previously exported JSON file.")
                    }
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Diagnostics & support")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                QtControls2.Label {
                    Kirigami.FormData.label: i18n("API health:")
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    visible: advancedVisible(["api", "health", "rate", "limit", "status"])
                    text: liveWallpaper && liveWallpaper.apiHealthSummary
                        ? liveWallpaper.apiHealthSummary
                        : i18n("Apply Wallhaven Ex as the wallpaper type to see live API health.")
                }

                QtControls2.Button {
                    Kirigami.FormData.label: " "
                    visible: advancedVisible(["api", "health", "offline", "outage"])
                        && liveWallpaper
                        && liveWallpaper._apiOutageOffline
                    text: i18n("Resume online search")
                    enabled: liveWallpaper !== null
                    onClicked: {
                        if (liveWallpaper && liveWallpaper.clearApiOutageOffline)
                            liveWallpaper.clearApiOutageOffline(true);
                    }
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Leave temporary outage cache-only mode and try connecting to wallhaven.cc again.")
                }

                QtControls2.Button {
                    Kirigami.FormData.label: " "
                    visible: advancedVisible(["api", "health", "offline", "outage"])
                        && liveWallpaper
                        && !liveWallpaper._apiOutageOffline
                    text: i18n("Use cache until Wallhaven recovers")
                    enabled: liveWallpaper !== null
                    onClicked: {
                        if (liveWallpaper && liveWallpaper.enterApiOutageOffline)
                            liveWallpaper.enterApiOutageOffline(0);
                    }
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Temporarily stay on cached wallpapers without altering your permanent Offline-only setting.")
                }

                QtControls2.Label {
                    Kirigami.FormData.label: " "
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    opacity: 0.7
                    visible: advancedVisible(["api", "health", "rate", "limit"])
                        && liveWallpaper && liveWallpaper.apiHealth
                        && liveWallpaper.apiHealth.rateLimitCount > 0
                    text: liveWallpaper && liveWallpaper.apiHealth
                        ? i18n("Rate-limit hits this session: %1. Last at %2.",
                               liveWallpaper.apiHealth.rateLimitCount,
                               liveWallpaper.apiHealth.lastRateLimitAt || "—")
                        : ""
                }

                QtControls2.CheckBox {
                    id: debugLogCheck

                    Kirigami.FormData.label: i18n("Debug logging:")
                    text: i18n("Write diagnostic events to the cache log file")
                    visible: advancedVisible(["debug", "log", "diagnostics", "troubleshooting"])
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Appends detailed runtime events to wallhaven-debug.log in your cache directory for troubleshooting.")
                }

                QtControls2.Button {
                    Kirigami.FormData.label: " "
                    visible: advancedVisible(["debug", "log", "diagnostics", "troubleshooting"])
                    text: i18n("Show recent log")
                    enabled: liveWallpaper !== null && debugLogCheck.checked
                    onClicked: {
                        if (liveWallpaper && liveWallpaper.showDebugLogTail)
                            liveWallpaper.showDebugLogTail();

                    }
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Display the most recent entries from wallhaven-debug.log.")
                }

                Flow {
                    Kirigami.FormData.label: i18n("Troubleshooting:")
                    Layout.fillWidth: true
                    visible: advancedVisible(["debug", "info", "github", "issue", "bug", "report", "file", "troubleshooting"])
                    spacing: Kirigami.Units.smallSpacing

                    QtControls2.Button {
                        text: i18n("Copy debug info")
                        enabled: liveWallpaper !== null
                        onClicked: {
                            if (liveWallpaper && liveWallpaper.copyDebugInfo)
                                liveWallpaper.copyDebugInfo();

                        }
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Copy a summary of plugin version, D-Bus status, cache counts, and active settings to the clipboard.")
                    }

                    QtControls2.Button {
                        text: i18n("Copy GitHub issue template")
                        enabled: liveWallpaper !== null
                        onClicked: {
                            if (liveWallpaper && liveWallpaper.copyGithubIssue)
                                liveWallpaper.copyGithubIssue();

                        }
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Copy a pre-filled Markdown issue report template ready to paste into GitHub.")
                    }

                    QtControls2.Button {
                        text: i18n("Export bug report…")
                        enabled: liveWallpaper !== null
                        onClicked: bugReportExportDialog.open()
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Save a JSON diagnostics bundle (respecting Export privacy above) for attaching to a bug report.")
                    }
                }

                QtControls2.Button {
                    Kirigami.FormData.label: i18n("Welcome wizard:")
                    visible: advancedVisible(["setup", "wizard", "welcome"])
                    text: i18n("Show welcome wizard again")
                    onClicked: root.resetSetupWizard()
                    hoverEnabled: true
                    QtControls2.ToolTip.visible: hovered
                    QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QtControls2.ToolTip.text: i18n("Re-display the first-run welcome panel at the top of the settings dialog.")
                }
            }

        }

        // About
        QtControls2.ScrollView {
            id: aboutScroll

            contentWidth: availableWidth
            contentHeight: aboutForm.implicitHeight + root.tabBottomPadding
            clip: true

            Kirigami.FormLayout {
                id: aboutForm

                width: aboutScroll.availableWidth
                twinFormLayouts: typeof appearanceRoot !== "undefined" ? [appearanceRoot.parentLayout] : []

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Plugin")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                RowLayout {
                    Kirigami.FormData.label: i18n("Name:")
                    visible: rowVisible(["about", "version", "name", "plugin"])
                    spacing: Kirigami.Units.smallSpacing

                    Kirigami.Icon {
                        source: "preferences-desktop-wallpaper"
                        Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                        Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
                    }

                    QtControls2.Label {
                        text: i18n("Wallhaven Ex")
                        font.bold: true
                    }
                }

                QtControls2.Label {
                    Kirigami.FormData.label: i18n("Version:")
                    visible: rowVisible(["about", "version"])
                    text: Wallhaven.pluginVersion()
                }

                QtControls2.Label {
                    Kirigami.FormData.label: i18n("Package ID:")
                    visible: rowVisible(["about", "version", "package", "id"])
                    text: "org.uhax.wallhavenex"
                }

                QtControls2.Label {
                    Kirigami.FormData.label: i18n("D-Bus helper:")
                    visible: rowVisible(["about", "dbus", "status", "version"])
                    text: root.dbusServiceOnline ? i18n("Online (org.uhax.wallhavenex)") : i18n("Offline")
                }

                QtControls2.Label {
                    Kirigami.FormData.label: i18n("Description:")
                    visible: rowVisible(["about", "description"])
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    opacity: 0.85
                    text: i18n("Unofficial KDE Plasma 6 wallpaper plugin for wallhaven.cc with search, collections, favorites, local folders, slideshow controls, effects, disk caching, and customizable desktop context menu actions.")
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Authors & license")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                QtControls2.Label {
                    Kirigami.FormData.label: i18n("Maintainer:")
                    visible: rowVisible(["about", "author", "authors", "credits", "uhax"])
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    text: i18n("UHAX (Wallhaven Ex port and maintenance)")
                }

                QtControls2.Label {
                    Kirigami.FormData.label: i18n("Original author:")
                    visible: rowVisible(["about", "author", "authors", "credits", "mcdowell"])
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    text: i18n("Robert McDowell (Original Wallhaven Plasma 6 plugin)")
                }

                QtControls2.Label {
                    Kirigami.FormData.label: i18n("License:")
                    visible: rowVisible(["about", "license", "credits"])
                    text: i18n("GPL-2.0-or-later")
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: i18n("Links")
                    Kirigami.FormData.isSection: true
                    visible: root.settingsFilter === ""
                }

                Flow {
                    Kirigami.FormData.label: i18n("Resources:")
                    Layout.fillWidth: true
                    visible: rowVisible(["about", "website", "github", "links"])
                    spacing: Kirigami.Units.smallSpacing

                    QtControls2.Button {
                        icon.name: "internet-web-browser"
                        text: i18n("Wallhaven Ex on GitHub")
                        onClicked: Qt.openUrlExternally("https://github.com/UHAXM1/wallhaven-ex")
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Open the Wallhaven Ex GitHub repository in your web browser.")
                    }

                    QtControls2.Button {
                        icon.name: "internet-web-browser"
                        text: i18n("Original Upstream Project")
                        onClicked: Qt.openUrlExternally("https://github.com/doodersrage/wallhaven-plasma-6-plugin")
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Open Robert McDowell's original Wallhaven Plasma 6 plugin repository.")
                    }

                    QtControls2.Button {
                        icon.name: "internet-web-browser"
                        text: i18n("Wallhaven.cc")
                        onClicked: Qt.openUrlExternally("https://wallhaven.cc")
                        hoverEnabled: true
                        QtControls2.ToolTip.visible: hovered
                        QtControls2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QtControls2.ToolTip.text: i18n("Open wallhaven.cc in your web browser.")
                    }
                }
            }

        }

    }

    FolderDialog {
        id: localFolderDialog
        title: i18n("Choose local wallpaper folder")
        onAccepted: {
            var u = String(selectedFolder || "");
            if (u.indexOf("file://") === 0)
                u = decodeURIComponent(u.substring(7));
            if (u)
                localFolderField.text = u;
        }
    }

    FileDialog {
        id: importSettingsDialog

        title: i18n("Import Wallhaven Ex Settings")
        nameFilters: [i18n("JSON files (*.json)")]
        fileMode: FileDialog.OpenFile
        onAccepted: settingsImportLoader.load(selectedFile)
    }

    FileDialog {
        id: exportSettingsDialog

        title: i18n("Export Wallhaven Ex Settings")
        nameFilters: [i18n("JSON files (*.json)")]
        fileMode: FileDialog.SaveFile
        defaultSuffix: "json"
        onAccepted: {
            if (liveWallpaper && liveWallpaper.exportSettingsToFile) {
                liveWallpaper.exportSettingsToFile(selectedFile);
                importExportStatus.text = i18n("Settings exported to file.");
            }
        }
    }

    FileDialog {
        id: bugReportExportDialog

        title: i18n("Export Wallhaven Ex Bug Report")
        nameFilters: [i18n("JSON files (*.json)")]
        fileMode: FileDialog.SaveFile
        defaultSuffix: "json"
        onAccepted: {
            if (liveWallpaper && liveWallpaper.exportDebugBundleToFile) {
                liveWallpaper.exportDebugBundleToFile(selectedFile);
            }
        }
    }

    QtObject {
        id: settingsImportLoader

        function localPathFromUrl(fileUrl) {
            var path = String(fileUrl || "");
            if (path.indexOf("file://") === 0) {
                path = path.substring(7);
            }
            return decodeURIComponent(path);
        }

        function load(fileUrl) {
            if (liveWallpaper && liveWallpaper.importSettingsFromFile) {
                liveWallpaper.importSettingsFromFile(localPathFromUrl(fileUrl));
                importExportStatus.text = i18n("Importing settings…");
                return;
            }
            importExportStatus.text = i18n("Apply Wallhaven as the wallpaper type to import settings.");
        }

    }

    Connections {
        target: liveWallpaper
        enabled: liveWallpaper !== null
        ignoreUnknownSignals: true

        function onWallpaperHistoryEntriesChanged() {
            root.refreshHistoryModel();
        }

        function onDiskCacheEntryCountChanged() {
            root.refreshCacheModel();
        }
    }

    // A Connections block on wallpaperConfiguration used to sit here. Its
    // per-key handlers (onPreviewImageChanged, …) never ran: Qt does not
    // connect them for capitalized KConfig keys. The thumbnail and history
    // already follow their bindings/timer; only the file preview needs a nudge,
    // because its path stays the same while the image behind it changes.
    onPreviewWallpaperIdChanged: {
        if (typeof filePreviewImage === "undefined" || !filePreviewImage)
            return ;

        filePreviewImage.source = "";
        filePreviewImage.source = Qt.binding(function() {
            return root.previewFileUrl;
        });
    }

}
