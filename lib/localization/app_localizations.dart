import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'localization/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'xplayer'**
  String get appTitle;

  /// No description provided for @appDescription.
  ///
  /// In en, this message translates to:
  /// **'A free, open-source IPTV/M3U player'**
  String get appDescription;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @switchLanguage.
  ///
  /// In en, this message translates to:
  /// **'Switch Language'**
  String get switchLanguage;

  /// No description provided for @currentVersion.
  ///
  /// In en, this message translates to:
  /// **'Current Version'**
  String get currentVersion;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @refreshChannels.
  ///
  /// In en, this message translates to:
  /// **'Refresh Channels'**
  String get refreshChannels;

  /// No description provided for @refreshProgrammes.
  ///
  /// In en, this message translates to:
  /// **'Refresh Programmes'**
  String get refreshProgrammes;

  /// No description provided for @playlist.
  ///
  /// In en, this message translates to:
  /// **'Playlist'**
  String get playlist;

  /// No description provided for @epg.
  ///
  /// In en, this message translates to:
  /// **'TV Guide'**
  String get epg;

  /// No description provided for @epgEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No programme guide for this playlist'**
  String get epgEmptyTitle;

  /// No description provided for @epgEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Add a source with EPG (x-tvg-url) on the Playlists page, then the schedule shows up here.'**
  String get epgEmptyHint;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @updatingChannels.
  ///
  /// In en, this message translates to:
  /// **'Updating Channels...'**
  String get updatingChannels;

  /// No description provided for @channelsUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Channels Updated Successfully'**
  String get channelsUpdatedSuccessfully;

  /// No description provided for @channelsUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Channels Update Failed: {error}'**
  String channelsUpdateFailed(Object error);

  /// No description provided for @programmesUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Programmes Updated Successfully'**
  String get programmesUpdatedSuccessfully;

  /// No description provided for @programmesUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Programmes Update Failed: {error}'**
  String programmesUpdateFailed(Object error);

  /// No description provided for @addPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Add Playlist'**
  String get addPlaylist;

  /// No description provided for @noChannelsFound.
  ///
  /// In en, this message translates to:
  /// **'No Channels Found~'**
  String get noChannelsFound;

  /// No description provided for @selectPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Select Playlist'**
  String get selectPlaylist;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @addPlaylistTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add Playlist'**
  String get addPlaylistTooltip;

  /// No description provided for @deleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Deleted Successfully'**
  String get deleteSuccess;

  /// No description provided for @updateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Updated Successfully'**
  String get updateSuccess;

  /// No description provided for @refreshSuccess.
  ///
  /// In en, this message translates to:
  /// **'Refreshed Successfully'**
  String get refreshSuccess;

  /// No description provided for @refreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Refresh Failed: {error}'**
  String refreshFailed(Object error);

  /// No description provided for @favorited.
  ///
  /// In en, this message translates to:
  /// **'Favorited'**
  String get favorited;

  /// No description provided for @favorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get favorite;

  /// No description provided for @removedFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'Removed from Favorites'**
  String get removedFromFavorites;

  /// No description provided for @addedToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Added to Favorites'**
  String get addedToFavorites;

  /// No description provided for @operationFailed.
  ///
  /// In en, this message translates to:
  /// **'Operation Failed: {error}'**
  String operationFailed(Object error);

  /// No description provided for @noInternet.
  ///
  /// In en, this message translates to:
  /// **'No Internet'**
  String get noInternet;

  /// No description provided for @channelSource.
  ///
  /// In en, this message translates to:
  /// **'Channel Source'**
  String get channelSource;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @channelList.
  ///
  /// In en, this message translates to:
  /// **'Channel List'**
  String get channelList;

  /// No description provided for @source.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get source;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @channelSelect.
  ///
  /// In en, this message translates to:
  /// **'Channel Select'**
  String get channelSelect;

  /// No description provided for @sourceSwitch.
  ///
  /// In en, this message translates to:
  /// **'Source Switch'**
  String get sourceSwitch;

  /// No description provided for @programme.
  ///
  /// In en, this message translates to:
  /// **'Programme'**
  String get programme;

  /// No description provided for @unfavorite.
  ///
  /// In en, this message translates to:
  /// **'Unfavorite'**
  String get unfavorite;

  /// No description provided for @timeFormat.
  ///
  /// In en, this message translates to:
  /// **'HH:mm'**
  String get timeFormat;

  /// No description provided for @editPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Edit Playlist'**
  String get editPlaylist;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'create'**
  String get add;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @url.
  ///
  /// In en, this message translates to:
  /// **'URL'**
  String get url;

  /// No description provided for @nameAndUrlRequired.
  ///
  /// In en, this message translates to:
  /// **'Name and URL cannot be empty'**
  String get nameAndUrlRequired;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Confirm Delete'**
  String get confirmDelete;

  /// No description provided for @areYouSureToDelete.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this item?'**
  String get areYouSureToDelete;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @pleaseSelect.
  ///
  /// In en, this message translates to:
  /// **'Please Select'**
  String get pleaseSelect;

  /// No description provided for @unknownOption.
  ///
  /// In en, this message translates to:
  /// **'Unknown Option'**
  String get unknownOption;

  /// No description provided for @loadingFailed.
  ///
  /// In en, this message translates to:
  /// **'Loading Failed'**
  String get loadingFailed;

  /// No description provided for @retrying.
  ///
  /// In en, this message translates to:
  /// **'Retrying'**
  String get retrying;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @buffering.
  ///
  /// In en, this message translates to:
  /// **'Buffering...'**
  String get buffering;

  /// No description provided for @remoteInput.
  ///
  /// In en, this message translates to:
  /// **'Remote Input'**
  String get remoteInput;

  /// No description provided for @selectTv.
  ///
  /// In en, this message translates to:
  /// **'Select TV'**
  String get selectTv;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @connectedTo.
  ///
  /// In en, this message translates to:
  /// **'Connected: {name}@{host}'**
  String connectedTo(Object host, Object name);

  /// No description provided for @remoteKeys.
  ///
  /// In en, this message translates to:
  /// **'Remote Keys'**
  String get remoteKeys;

  /// No description provided for @up.
  ///
  /// In en, this message translates to:
  /// **'Up'**
  String get up;

  /// No description provided for @down.
  ///
  /// In en, this message translates to:
  /// **'Down'**
  String get down;

  /// No description provided for @left.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get left;

  /// No description provided for @right.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get right;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @deleteKey.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteKey;

  /// No description provided for @inputPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Type to send to TV'**
  String get inputPlaceholder;

  /// No description provided for @pickLocalM3u.
  ///
  /// In en, this message translates to:
  /// **'Pick local M3U'**
  String get pickLocalM3u;

  /// No description provided for @nameAndUrlOrFileRequired.
  ///
  /// In en, this message translates to:
  /// **'Name and URL or local file is required'**
  String get nameAndUrlOrFileRequired;

  /// No description provided for @testChannels.
  ///
  /// In en, this message translates to:
  /// **'Test Channels'**
  String get testChannels;

  /// No description provided for @testing.
  ///
  /// In en, this message translates to:
  /// **'Testing'**
  String get testing;

  /// No description provided for @testingChannels.
  ///
  /// In en, this message translates to:
  /// **'Testing channels...'**
  String get testingChannels;

  /// No description provided for @testCompleted.
  ///
  /// In en, this message translates to:
  /// **'Test completed'**
  String get testCompleted;

  /// No description provided for @testFailed.
  ///
  /// In en, this message translates to:
  /// **'Test failed: {error}'**
  String testFailed(Object error);

  /// No description provided for @testCancelled.
  ///
  /// In en, this message translates to:
  /// **'Test cancelled'**
  String get testCancelled;

  /// No description provided for @checkUpdate.
  ///
  /// In en, this message translates to:
  /// **'Check for Updates'**
  String get checkUpdate;

  /// No description provided for @checkingUpdate.
  ///
  /// In en, this message translates to:
  /// **'Checking for updates...'**
  String get checkingUpdate;

  /// No description provided for @checkUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Update check failed: {error}'**
  String checkUpdateFailed(Object error);

  /// No description provided for @alreadyLatestVersion.
  ///
  /// In en, this message translates to:
  /// **'Already up to date'**
  String get alreadyLatestVersion;

  /// No description provided for @permissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission Denied'**
  String get permissionDenied;

  /// No description provided for @permissionDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'The app needs installation permission to complete the update.\nWould you like to open settings to grant permission?'**
  String get permissionDeniedMessage;

  /// No description provided for @goToSettings.
  ///
  /// In en, this message translates to:
  /// **'Go to Settings'**
  String get goToSettings;

  /// No description provided for @cachedVersionFound.
  ///
  /// In en, this message translates to:
  /// **'Cached Version Found'**
  String get cachedVersionFound;

  /// No description provided for @cachedVersionMessage.
  ///
  /// In en, this message translates to:
  /// **'A previously downloaded package was detected:'**
  String get cachedVersionMessage;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @size.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get size;

  /// No description provided for @downloadTime.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get downloadTime;

  /// No description provided for @useCachedVersion.
  ///
  /// In en, this message translates to:
  /// **'Would you like to use the cached package?'**
  String get useCachedVersion;

  /// No description provided for @useCache.
  ///
  /// In en, this message translates to:
  /// **'Use Cache'**
  String get useCache;

  /// No description provided for @redownload.
  ///
  /// In en, this message translates to:
  /// **'Redownload'**
  String get redownload;

  /// No description provided for @newVersionFound.
  ///
  /// In en, this message translates to:
  /// **'New Version {version} Available'**
  String newVersionFound(Object version);

  /// No description provided for @updateContent.
  ///
  /// In en, this message translates to:
  /// **'What\'s New:'**
  String get updateContent;

  /// No description provided for @noReleaseNotes.
  ///
  /// In en, this message translates to:
  /// **'No release notes available'**
  String get noReleaseNotes;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update Now'**
  String get updateNow;

  /// No description provided for @installUpdate.
  ///
  /// In en, this message translates to:
  /// **'Install Update'**
  String get installUpdate;

  /// No description provided for @downloadComplete.
  ///
  /// In en, this message translates to:
  /// **'Download complete. Install now?'**
  String get downloadComplete;

  /// No description provided for @installNow.
  ///
  /// In en, this message translates to:
  /// **'Install Now'**
  String get installNow;

  /// No description provided for @downloadingUpdate.
  ///
  /// In en, this message translates to:
  /// **'Downloading Update'**
  String get downloadingUpdate;

  /// No description provided for @downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading... {progress}%'**
  String downloading(Object progress);

  /// No description provided for @downloadInBackground.
  ///
  /// In en, this message translates to:
  /// **'Background Download'**
  String get downloadInBackground;

  /// No description provided for @recommendedSources.
  ///
  /// In en, this message translates to:
  /// **'Recommended Sources'**
  String get recommendedSources;

  /// No description provided for @recommendedSourcesDesc.
  ///
  /// In en, this message translates to:
  /// **'Add public iptv-org channels in one tap'**
  String get recommendedSourcesDesc;

  /// No description provided for @presetChina.
  ///
  /// In en, this message translates to:
  /// **'China'**
  String get presetChina;

  /// No description provided for @presetSports.
  ///
  /// In en, this message translates to:
  /// **'Sports'**
  String get presetSports;

  /// No description provided for @presetNews.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get presetNews;

  /// No description provided for @presetAll.
  ///
  /// In en, this message translates to:
  /// **'All Channels'**
  String get presetAll;

  /// No description provided for @presetDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Channels come from public open-source IPTV projects (aggregation only) and can be removed anytime.'**
  String get presetDisclaimer;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @searchChannelsHint.
  ///
  /// In en, this message translates to:
  /// **'Search channel name'**
  String get searchChannelsHint;

  /// No description provided for @allGroups.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allGroups;

  /// No description provided for @groups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get groups;

  /// No description provided for @updateProxy.
  ///
  /// In en, this message translates to:
  /// **'Proxy'**
  String get updateProxy;

  /// No description provided for @updateProxyHint.
  ///
  /// In en, this message translates to:
  /// **'HTTP proxy (host:port) to speed up downloads on restricted networks; empty = direct. Note: the live video stream itself cannot be routed through an HTTP proxy (player limitation).'**
  String get updateProxyHint;

  /// No description provided for @proxyForUpdate.
  ///
  /// In en, this message translates to:
  /// **'Use for app update download'**
  String get proxyForUpdate;

  /// No description provided for @proxyForSource.
  ///
  /// In en, this message translates to:
  /// **'Use for fetching playlists / EPG'**
  String get proxyForSource;

  /// No description provided for @reloadingAttempt.
  ///
  /// In en, this message translates to:
  /// **'Reloading… (attempt {count})'**
  String reloadingAttempt(Object count);

  /// No description provided for @filterTitle.
  ///
  /// In en, this message translates to:
  /// **'Search & Filter'**
  String get filterTitle;

  /// No description provided for @itemSize.
  ///
  /// In en, this message translates to:
  /// **'Item Size'**
  String get itemSize;

  /// No description provided for @themeColor.
  ///
  /// In en, this message translates to:
  /// **'Theme color'**
  String get themeColor;

  /// No description provided for @noProgramme.
  ///
  /// In en, this message translates to:
  /// **'No programme guide for this channel'**
  String get noProgramme;

  /// No description provided for @exitAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit App'**
  String get exitAppTitle;

  /// No description provided for @exitAppMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to exit?'**
  String get exitAppMessage;

  /// No description provided for @exit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exit;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @operationHints.
  ///
  /// In en, this message translates to:
  /// **'Controls'**
  String get operationHints;

  /// No description provided for @hintSwitchChannel.
  ///
  /// In en, this message translates to:
  /// **'Switch channel: ↑↓ or swipe up/down'**
  String get hintSwitchChannel;

  /// No description provided for @hintChannelList.
  ///
  /// In en, this message translates to:
  /// **'Channel list: ← or swipe left'**
  String get hintChannelList;

  /// No description provided for @hintSwitchSource.
  ///
  /// In en, this message translates to:
  /// **'Switch source: → or swipe right'**
  String get hintSwitchSource;

  /// No description provided for @hintMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu: OK or tap screen'**
  String get hintMenu;

  /// No description provided for @hintGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get hintGotIt;

  /// No description provided for @hideUnplayable.
  ///
  /// In en, this message translates to:
  /// **'Hide unplayable'**
  String get hideUnplayable;

  /// No description provided for @autoRefreshOnLaunch.
  ///
  /// In en, this message translates to:
  /// **'Auto-update on launch'**
  String get autoRefreshOnLaunch;

  /// No description provided for @nowPlaying.
  ///
  /// In en, this message translates to:
  /// **'Now: {title}'**
  String nowPlaying(Object title);

  /// No description provided for @diagLog.
  ///
  /// In en, this message translates to:
  /// **'Log Center'**
  String get diagLog;

  /// No description provided for @openSourceLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source Licenses'**
  String get openSourceLicenses;

  /// No description provided for @githubTvHint.
  ///
  /// In en, this message translates to:
  /// **'Open this URL in a browser on your phone or computer:'**
  String get githubTvHint;

  /// No description provided for @recentlyPlayed.
  ///
  /// In en, this message translates to:
  /// **'Recently Played'**
  String get recentlyPlayed;

  /// No description provided for @showRecentOnHome.
  ///
  /// In en, this message translates to:
  /// **'Show Recently Played on Home'**
  String get showRecentOnHome;

  /// No description provided for @showFavoritesOnHome.
  ///
  /// In en, this message translates to:
  /// **'Show Favorites on Home'**
  String get showFavoritesOnHome;

  /// No description provided for @playlistNameExists.
  ///
  /// In en, this message translates to:
  /// **'A playlist with this name already exists'**
  String get playlistNameExists;

  /// No description provided for @epgNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get epgNext;

  /// No description provided for @epgRemaining.
  ///
  /// In en, this message translates to:
  /// **'{min} min left'**
  String epgRemaining(Object min);

  /// No description provided for @castToTv.
  ///
  /// In en, this message translates to:
  /// **'Cast to TV'**
  String get castToTv;

  /// No description provided for @castingTo.
  ///
  /// In en, this message translates to:
  /// **'Casting to {name}'**
  String castingTo(Object name);

  /// No description provided for @stopCast.
  ///
  /// In en, this message translates to:
  /// **'Stop casting'**
  String get stopCast;

  /// No description provided for @castSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching for devices…'**
  String get castSearching;

  /// No description provided for @castNoDevice.
  ///
  /// In en, this message translates to:
  /// **'No devices found'**
  String get castNoDevice;

  /// No description provided for @castNoDeviceHint.
  ///
  /// In en, this message translates to:
  /// **'Make sure the TV and phone are on the same Wi-Fi and DLNA/casting is enabled on the TV'**
  String get castNoDeviceHint;

  /// No description provided for @castStarted.
  ///
  /// In en, this message translates to:
  /// **'Casting to {name}'**
  String castStarted(Object name);

  /// No description provided for @castFailed.
  ///
  /// In en, this message translates to:
  /// **'Cast failed — this device may not support this source'**
  String get castFailed;

  /// No description provided for @tvResumeHint.
  ///
  /// In en, this message translates to:
  /// **'Press MENU to resume'**
  String get tvResumeHint;

  /// No description provided for @miniPlayerOnExit.
  ///
  /// In en, this message translates to:
  /// **'Mini player on home'**
  String get miniPlayerOnExit;

  /// No description provided for @miniPlayerOnExitHint.
  ///
  /// In en, this message translates to:
  /// **'Keep playing in a corner window when returning home'**
  String get miniPlayerOnExitHint;

  /// No description provided for @pipOnLeave.
  ///
  /// In en, this message translates to:
  /// **'Picture-in-picture'**
  String get pipOnLeave;

  /// No description provided for @pipOnLeaveHint.
  ///
  /// In en, this message translates to:
  /// **'Keep playing in a system PiP window when leaving the app'**
  String get pipOnLeaveHint;

  /// No description provided for @lanSync.
  ///
  /// In en, this message translates to:
  /// **'LAN Sync'**
  String get lanSync;

  /// No description provided for @lanSyncOpen.
  ///
  /// In en, this message translates to:
  /// **'Allow Sync'**
  String get lanSyncOpen;

  /// No description provided for @lanSyncOpenHint.
  ///
  /// In en, this message translates to:
  /// **'While open, other devices on the LAN can pull this device\'s config.'**
  String get lanSyncOpenHint;

  /// No description provided for @lanSyncStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get lanSyncStop;

  /// No description provided for @lanSyncSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching for devices…'**
  String get lanSyncSearching;

  /// No description provided for @lanSyncRemaining.
  ///
  /// In en, this message translates to:
  /// **'Auto-closes in {s}s'**
  String lanSyncRemaining(int s);

  /// No description provided for @syncApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get syncApply;

  /// No description provided for @syncPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Preview Sync'**
  String get syncPreviewTitle;

  /// No description provided for @syncSecPlaylists.
  ///
  /// In en, this message translates to:
  /// **'Playlists'**
  String get syncSecPlaylists;

  /// No description provided for @syncSecSettings.
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get syncSecSettings;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to fetch config'**
  String get syncFailed;

  /// No description provided for @syncResult.
  ///
  /// In en, this message translates to:
  /// **'Applied: {pl} playlists, {fav} favorites, {st} settings'**
  String syncResult(int pl, int fav, int st);

  /// No description provided for @allChannels.
  ///
  /// In en, this message translates to:
  /// **'All Channels'**
  String get allChannels;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearAll;

  /// No description provided for @sleepTimer.
  ///
  /// In en, this message translates to:
  /// **'Sleep Timer'**
  String get sleepTimer;

  /// No description provided for @sleepOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get sleepOff;

  /// No description provided for @sleepMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String sleepMinutes(int n);

  /// No description provided for @sleepStopped.
  ///
  /// In en, this message translates to:
  /// **'Sleep timer stopped playback'**
  String get sleepStopped;

  /// No description provided for @audioTrack.
  ///
  /// In en, this message translates to:
  /// **'Audio Track'**
  String get audioTrack;

  /// No description provided for @secNetwork.
  ///
  /// In en, this message translates to:
  /// **'Buffer / Network'**
  String get secNetwork;

  /// No description provided for @secRecovery.
  ///
  /// In en, this message translates to:
  /// **'Recovery'**
  String get secRecovery;

  /// No description provided for @infoBuffered.
  ///
  /// In en, this message translates to:
  /// **'Buffered'**
  String get infoBuffered;

  /// No description provided for @infoBandwidth.
  ///
  /// In en, this message translates to:
  /// **'Bandwidth'**
  String get infoBandwidth;

  /// No description provided for @infoDropped.
  ///
  /// In en, this message translates to:
  /// **'Dropped Frames'**
  String get infoDropped;

  /// No description provided for @infoRebuffer.
  ///
  /// In en, this message translates to:
  /// **'Rebuffers'**
  String get infoRebuffer;

  /// No description provided for @infoFrameRate.
  ///
  /// In en, this message translates to:
  /// **'Frame Rate'**
  String get infoFrameRate;

  /// No description provided for @infoHdr.
  ///
  /// In en, this message translates to:
  /// **'HDR'**
  String get infoHdr;

  /// No description provided for @infoLastError.
  ///
  /// In en, this message translates to:
  /// **'Last Error'**
  String get infoLastError;

  /// No description provided for @infoRetries.
  ///
  /// In en, this message translates to:
  /// **'Retries'**
  String get infoRetries;

  /// No description provided for @logLevelDebug.
  ///
  /// In en, this message translates to:
  /// **'Debug'**
  String get logLevelDebug;

  /// No description provided for @logLevelInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get logLevelInfo;

  /// No description provided for @logLevelWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get logLevelWarning;

  /// No description provided for @logLevelError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get logLevelError;

  /// No description provided for @renderMode.
  ///
  /// In en, this message translates to:
  /// **'Render Mode'**
  String get renderMode;

  /// No description provided for @renderModeHint.
  ///
  /// In en, this message translates to:
  /// **'On = SurfaceView (sharper on TV); Off = Texture (most compatible)'**
  String get renderModeHint;

  /// No description provided for @playerEngine.
  ///
  /// In en, this message translates to:
  /// **'Player Engine'**
  String get playerEngine;

  /// No description provided for @playerEngineNative.
  ///
  /// In en, this message translates to:
  /// **'Native (SurfaceView)'**
  String get playerEngineNative;

  /// No description provided for @playerEngineVideoPlayer.
  ///
  /// In en, this message translates to:
  /// **'video_player'**
  String get playerEngineVideoPlayer;

  /// No description provided for @streamInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get streamInfo;

  /// No description provided for @infoChannel.
  ///
  /// In en, this message translates to:
  /// **'Channel'**
  String get infoChannel;

  /// No description provided for @infoSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get infoSource;

  /// No description provided for @infoRenderSurface.
  ///
  /// In en, this message translates to:
  /// **'Render'**
  String get infoRenderSurface;

  /// No description provided for @infoPlayState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get infoPlayState;

  /// No description provided for @infoResolution.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get infoResolution;

  /// No description provided for @infoCodecs.
  ///
  /// In en, this message translates to:
  /// **'Codecs'**
  String get infoCodecs;

  /// No description provided for @infoTtff.
  ///
  /// In en, this message translates to:
  /// **'First Frame'**
  String get infoTtff;

  /// No description provided for @infoSwitchRender.
  ///
  /// In en, this message translates to:
  /// **'Switch Render'**
  String get infoSwitchRender;

  /// No description provided for @secVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get secVideo;

  /// No description provided for @secAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get secAudio;

  /// No description provided for @secVariants.
  ///
  /// In en, this message translates to:
  /// **'Bitrate Variants'**
  String get secVariants;

  /// No description provided for @quality.
  ///
  /// In en, this message translates to:
  /// **'Quality'**
  String get quality;

  /// No description provided for @actionCast.
  ///
  /// In en, this message translates to:
  /// **'Cast'**
  String get actionCast;

  /// No description provided for @actionSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get actionSleep;

  /// No description provided for @actionRotate.
  ///
  /// In en, this message translates to:
  /// **'Rotate'**
  String get actionRotate;

  /// No description provided for @actionDiag.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get actionDiag;

  /// No description provided for @qualityAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get qualityAuto;

  /// No description provided for @infoActiveDecoder.
  ///
  /// In en, this message translates to:
  /// **'Active Decoder'**
  String get infoActiveDecoder;

  /// No description provided for @infoVideoCodec.
  ///
  /// In en, this message translates to:
  /// **'Video Codec'**
  String get infoVideoCodec;

  /// No description provided for @infoBitrate.
  ///
  /// In en, this message translates to:
  /// **'Bitrate'**
  String get infoBitrate;

  /// No description provided for @infoAudioCodec.
  ///
  /// In en, this message translates to:
  /// **'Audio Codec'**
  String get infoAudioCodec;

  /// No description provided for @infoAudioDecoder.
  ///
  /// In en, this message translates to:
  /// **'Audio Decoder'**
  String get infoAudioDecoder;

  /// No description provided for @infoTier2Hint.
  ///
  /// In en, this message translates to:
  /// **'Dropped frames, audio path, and A-V sync diagnostics are not yet available.'**
  String get infoTier2Hint;

  /// No description provided for @proStudio.
  ///
  /// In en, this message translates to:
  /// **'Guide Studio'**
  String get proStudio;

  /// No description provided for @proStudioLead.
  ///
  /// In en, this message translates to:
  /// **'Find a channel. Follow a show.'**
  String get proStudioLead;

  /// No description provided for @proStudioDescription.
  ///
  /// In en, this message translates to:
  /// **'Search all your playlists and keep an eye on the shows you follow as your own guide updates.'**
  String get proStudioDescription;

  /// No description provided for @proChannelFinder.
  ///
  /// In en, this message translates to:
  /// **'Search across playlists'**
  String get proChannelFinder;

  /// No description provided for @proChannelDetail.
  ///
  /// In en, this message translates to:
  /// **'Find a channel by name and play it from its original playlist.'**
  String get proChannelDetail;

  /// No description provided for @proProgrammeFinder.
  ///
  /// In en, this message translates to:
  /// **'Find live and upcoming shows'**
  String get proProgrammeFinder;

  /// No description provided for @proProgrammeDetail.
  ///
  /// In en, this message translates to:
  /// **'Look up a programme by title and see when and where it airs.'**
  String get proProgrammeDetail;

  /// No description provided for @proTracker.
  ///
  /// In en, this message translates to:
  /// **'Follow shows by keyword'**
  String get proTracker;

  /// No description provided for @proTrackerDetail.
  ///
  /// In en, this message translates to:
  /// **'Save a title keyword. Its upcoming broadcasts appear together when your guide refreshes.'**
  String get proTrackerDetail;

  /// No description provided for @proLifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime'**
  String get proLifetime;

  /// No description provided for @proYearly.
  ///
  /// In en, this message translates to:
  /// **'Annual'**
  String get proYearly;

  /// No description provided for @proMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get proMonthly;

  /// No description provided for @proOneTime.
  ///
  /// In en, this message translates to:
  /// **'Pay once'**
  String get proOneTime;

  /// No description provided for @proAnnualRenew.
  ///
  /// In en, this message translates to:
  /// **'Renews every year'**
  String get proAnnualRenew;

  /// No description provided for @proMonthlyRenew.
  ///
  /// In en, this message translates to:
  /// **'Renews every month'**
  String get proMonthlyRenew;

  /// No description provided for @proActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get proActive;

  /// No description provided for @proMember.
  ///
  /// In en, this message translates to:
  /// **'Your membership'**
  String get proMember;

  /// No description provided for @proPlans.
  ///
  /// In en, this message translates to:
  /// **'Choose your plan'**
  String get proPlans;

  /// No description provided for @proLifetimeBuy.
  ///
  /// In en, this message translates to:
  /// **'Unlock lifetime access'**
  String get proLifetimeBuy;

  /// No description provided for @proSubscribe.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get proSubscribe;

  /// No description provided for @proRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get proRestore;

  /// No description provided for @proManage.
  ///
  /// In en, this message translates to:
  /// **'Manage subscription'**
  String get proManage;

  /// No description provided for @proTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get proTerms;

  /// No description provided for @proPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get proPrivacy;

  /// No description provided for @proUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Prices are currently unavailable.'**
  String get proUnavailable;

  /// No description provided for @proStateError.
  ///
  /// In en, this message translates to:
  /// **'Could not check your purchases. Try again.'**
  String get proStateError;

  /// No description provided for @proRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get proRetry;

  /// No description provided for @proUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Membership requires iOS 15, iPadOS 15 or macOS 12 or later.'**
  String get proUnsupported;

  /// No description provided for @proRestoreNone.
  ///
  /// In en, this message translates to:
  /// **'No active purchases were found for this Apple Account.'**
  String get proRestoreNone;

  /// No description provided for @proRestored.
  ///
  /// In en, this message translates to:
  /// **'Your membership has been restored.'**
  String get proRestored;

  /// No description provided for @proPending.
  ///
  /// In en, this message translates to:
  /// **'Your purchase is awaiting approval.'**
  String get proPending;

  /// No description provided for @proPurchased.
  ///
  /// In en, this message translates to:
  /// **'Your Pro membership is ready.'**
  String get proPurchased;

  /// No description provided for @proStoreError.
  ///
  /// In en, this message translates to:
  /// **'The App Store could not complete this request. Please try again.'**
  String get proStoreError;

  /// No description provided for @proCancelNotice.
  ///
  /// In en, this message translates to:
  /// **'Buying lifetime access does not cancel your current subscription. Manage it in your Apple Account to avoid another renewal.'**
  String get proCancelNotice;

  /// No description provided for @proContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get proContinue;

  /// No description provided for @proBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get proBack;

  /// No description provided for @proSubscriptionNote.
  ///
  /// In en, this message translates to:
  /// **'Apple charges your account at confirmation. Subscriptions renew until cancelled in your Apple Account. Lifetime is a single purchase. All plans unlock the same tools.'**
  String get proSubscriptionNote;

  /// No description provided for @proOpenStudio.
  ///
  /// In en, this message translates to:
  /// **'Open Guide Studio'**
  String get proOpenStudio;

  /// No description provided for @proChannelsTab.
  ///
  /// In en, this message translates to:
  /// **'Channels'**
  String get proChannelsTab;

  /// No description provided for @proShowsTab.
  ///
  /// In en, this message translates to:
  /// **'Shows'**
  String get proShowsTab;

  /// No description provided for @proFollowingTab.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get proFollowingTab;

  /// No description provided for @proChannelQuery.
  ///
  /// In en, this message translates to:
  /// **'Search channel names'**
  String get proChannelQuery;

  /// No description provided for @proShowQuery.
  ///
  /// In en, this message translates to:
  /// **'Search programme titles'**
  String get proShowQuery;

  /// No description provided for @proFollow.
  ///
  /// In en, this message translates to:
  /// **'Follow this keyword'**
  String get proFollow;

  /// No description provided for @proUnfollow.
  ///
  /// In en, this message translates to:
  /// **'Remove keyword'**
  String get proUnfollow;

  /// No description provided for @proEmptyLibrary.
  ///
  /// In en, this message translates to:
  /// **'Import a playlist with channels to use Guide Studio.'**
  String get proEmptyLibrary;

  /// No description provided for @proNoGuide.
  ///
  /// In en, this message translates to:
  /// **'No upcoming programme data. Refresh the guide or add a playlist with an XMLTV guide.'**
  String get proNoGuide;

  /// No description provided for @proNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No matches. Try another keyword.'**
  String get proNoMatches;

  /// No description provided for @proNoFollowing.
  ///
  /// In en, this message translates to:
  /// **'In Shows, search for a title and follow its keyword to see the next broadcasts here.'**
  String get proNoFollowing;

  /// No description provided for @proFollowEmpty.
  ///
  /// In en, this message translates to:
  /// **'No upcoming broadcasts match your saved keywords yet.'**
  String get proFollowEmpty;

  /// No description provided for @proPartial.
  ///
  /// In en, this message translates to:
  /// **'Some playlists could not be loaded. Refresh to try again.'**
  String get proPartial;

  /// No description provided for @proRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh guide and playlists'**
  String get proRefresh;

  /// No description provided for @proNow.
  ///
  /// In en, this message translates to:
  /// **'Live now'**
  String get proNow;

  /// No description provided for @proBrowsePlans.
  ///
  /// In en, this message translates to:
  /// **'View membership options'**
  String get proBrowsePlans;

  /// No description provided for @proWatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Followed keywords'**
  String get proWatchTitle;

  /// No description provided for @proOpenChannel.
  ///
  /// In en, this message translates to:
  /// **'Play channel'**
  String get proOpenChannel;

  /// No description provided for @proLocalError.
  ///
  /// In en, this message translates to:
  /// **'Could not save your changes on this device.'**
  String get proLocalError;

  /// No description provided for @proLead.
  ///
  /// In en, this message translates to:
  /// **'Cross-device sync, TV casting & show tracking.'**
  String get proLead;

  /// No description provided for @proDescription.
  ///
  /// In en, this message translates to:
  /// **'Core playback, EPG, mini player, and launch auto-refresh are free. Pro unlocks XPlayer\'s cross-device workflow: cloud config snapshots with selective restore, LAN config sync across devices, remote URL push, DLNA casting, and keyword show tracking.'**
  String get proDescription;

  /// No description provided for @proBenefitSnapshotTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud Config Snapshots & Selective Restore'**
  String get proBenefitSnapshotTitle;

  /// No description provided for @proBenefitSnapshotDetail.
  ///
  /// In en, this message translates to:
  /// **'Package playlists, favorites, settings, and tracked keywords into versioned snapshots across iPhone, iPad, and Mac, with automatic merging and item-by-item selective restore.'**
  String get proBenefitSnapshotDetail;

  /// No description provided for @proBenefitLanTitle.
  ///
  /// In en, this message translates to:
  /// **'LAN Config Sync Across Devices'**
  String get proBenefitLanTitle;

  /// No description provided for @proBenefitLanDetail.
  ///
  /// In en, this message translates to:
  /// **'Preview and apply playlists, favorites, and proxy settings over local Wi-Fi across iPhone, iPad, Mac, and local smart TVs.'**
  String get proBenefitLanDetail;

  /// No description provided for @proBenefitRemoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Phone-to-TV Remote URL Push'**
  String get proBenefitRemoteTitle;

  /// No description provided for @proBenefitRemoteDetail.
  ///
  /// In en, this message translates to:
  /// **'Paste long M3U or XMLTV URLs on your phone and push them straight to XPlayer on your TV—no remote-control typing.'**
  String get proBenefitRemoteDetail;

  /// No description provided for @proBenefitCastTitle.
  ///
  /// In en, this message translates to:
  /// **'DLNA Casting to TV'**
  String get proBenefitCastTitle;

  /// No description provided for @proBenefitCastDetail.
  ///
  /// In en, this message translates to:
  /// **'Discover DLNA-compatible TVs and set-top boxes on your Wi-Fi and cast live channels to the big screen in one tap.'**
  String get proBenefitCastDetail;

  /// No description provided for @proBenefitTrackerTitle.
  ///
  /// In en, this message translates to:
  /// **'Programme Keyword Tracking'**
  String get proBenefitTrackerTitle;

  /// No description provided for @proBenefitTrackerDetail.
  ///
  /// In en, this message translates to:
  /// **'Save show keywords in Guide Studio and automatically collect upcoming broadcasts across all your playlists whenever your EPG updates.'**
  String get proBenefitTrackerDetail;

  /// No description provided for @proLegacyNotice.
  ///
  /// In en, this message translates to:
  /// **'Thanks for being an early user: LAN config sync, phone-to-TV remote URL push, and DLNA casting remain unlocked for you. Upgrade to Pro for cloud config snapshots with selective restore and programme keyword tracking.'**
  String get proLegacyNotice;

  /// No description provided for @proUnlockAction.
  ///
  /// In en, this message translates to:
  /// **'Unlock Pro'**
  String get proUnlockAction;

  /// No description provided for @drawerSecSync.
  ///
  /// In en, this message translates to:
  /// **'Sync & Devices'**
  String get drawerSecSync;

  /// No description provided for @icloudSync.
  ///
  /// In en, this message translates to:
  /// **'Cloud Snapshots'**
  String get icloudSync;

  /// No description provided for @icloudSyncSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Package your online playlists, favorite channels, settings, and tracked keywords into XPlayer config snapshots with automatic multi-device merging and selective restore across your Apple devices (stored privately in your Apple Account\'s iCloud).'**
  String get icloudSyncSubtitle;

  /// No description provided for @icloudCloudCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Latest Cloud Snapshot'**
  String get icloudCloudCardTitle;

  /// No description provided for @icloudNoSnapshot.
  ///
  /// In en, this message translates to:
  /// **'No config snapshot saved yet'**
  String get icloudNoSnapshot;

  /// No description provided for @icloudNoAccount.
  ///
  /// In en, this message translates to:
  /// **'iCloud storage is unavailable on this device. Sign in to your Apple Account in System Settings and enable iCloud, then refresh.'**
  String get icloudNoAccount;

  /// No description provided for @icloudSimulatorBadge.
  ///
  /// In en, this message translates to:
  /// **'Local Simulator Environment'**
  String get icloudSimulatorBadge;

  /// No description provided for @icloudSnapshotFrom.
  ///
  /// In en, this message translates to:
  /// **'From {device} · {time}'**
  String icloudSnapshotFrom(String device, String time);

  /// No description provided for @icloudSnapshotCounts.
  ///
  /// In en, this message translates to:
  /// **'{playlists} playlists · {favorites} favorites · {followed} keywords'**
  String icloudSnapshotCounts(int playlists, int favorites, int followed);

  /// No description provided for @icloudAutoSync.
  ///
  /// In en, this message translates to:
  /// **'Auto Snapshot & Merge'**
  String get icloudAutoSync;

  /// No description provided for @icloudAutoSyncHint.
  ///
  /// In en, this message translates to:
  /// **'Automatically save config snapshots on change and merge newer snapshots when opening on another Apple device'**
  String get icloudAutoSyncHint;

  /// No description provided for @icloudLocalSection.
  ///
  /// In en, this message translates to:
  /// **'Ready on This Device'**
  String get icloudLocalSection;

  /// No description provided for @icloudLocalFileSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count} local file playlist(s) (file://) are skipped and must be imported directly on each device.'**
  String icloudLocalFileSkipped(int count);

  /// No description provided for @icloudUploadNow.
  ///
  /// In en, this message translates to:
  /// **'Save Snapshot Now'**
  String get icloudUploadNow;

  /// No description provided for @icloudRestoreAll.
  ///
  /// In en, this message translates to:
  /// **'Merge & Restore All'**
  String get icloudRestoreAll;

  /// No description provided for @icloudRestoreSelective.
  ///
  /// In en, this message translates to:
  /// **'Preview & Select Items…'**
  String get icloudRestoreSelective;

  /// No description provided for @icloudClearBackup.
  ///
  /// In en, this message translates to:
  /// **'Delete Cloud Snapshot'**
  String get icloudClearBackup;

  /// No description provided for @icloudClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete the saved cloud config snapshot? Your local playlists and favorites on this device will not be removed.'**
  String get icloudClearConfirm;

  /// No description provided for @icloudUploadSuccess.
  ///
  /// In en, this message translates to:
  /// **'Config snapshot saved.'**
  String get icloudUploadSuccess;

  /// No description provided for @icloudClearedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Cloud snapshot deleted.'**
  String get icloudClearedSuccess;

  /// No description provided for @icloudPayloadTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Config snapshot exceeds the sync size limit. Trim unused playlists and try again.'**
  String get icloudPayloadTooLarge;

  /// No description provided for @icloudSyncError.
  ///
  /// In en, this message translates to:
  /// **'Could not complete snapshot sync. Please try again.'**
  String get icloudSyncError;

  /// No description provided for @syncSecFollowed.
  ///
  /// In en, this message translates to:
  /// **'Tracked Keywords'**
  String get syncSecFollowed;

  /// No description provided for @proTrackerGateHint.
  ///
  /// In en, this message translates to:
  /// **'Searching channels and shows is free. Unlock XPlayer Pro to save keywords and track upcoming broadcasts automatically.'**
  String get proTrackerGateHint;

  /// No description provided for @emptyStateTitle.
  ///
  /// In en, this message translates to:
  /// **'Import your M3U playlist to get started'**
  String get emptyStateTitle;

  /// No description provided for @emptyStateGuidance.
  ///
  /// In en, this message translates to:
  /// **'XPlayer is a pure M3U player with no built-in TV channels. Import your own M3U/M3U8 playlist, and sync effortlessly across iPhone, iPad, Mac, and local TVs.'**
  String get emptyStateGuidance;

  /// No description provided for @pasteM3uUrl.
  ///
  /// In en, this message translates to:
  /// **'Paste M3U URL'**
  String get pasteM3uUrl;

  /// No description provided for @pasteM3uClipboardEmpty.
  ///
  /// In en, this message translates to:
  /// **'No http/https link found in clipboard. Copy an M3U/M3U8 URL first.'**
  String get pasteM3uClipboardEmpty;

  /// No description provided for @loadSamplePlaylist.
  ///
  /// In en, this message translates to:
  /// **'Load Sample Playlist'**
  String get loadSamplePlaylist;

  /// No description provided for @loadSamplePlaylistHint.
  ///
  /// In en, this message translates to:
  /// **'Loads 2 open demo streams + rolling EPG in 1 tap so you can test playback and the TV guide right away.'**
  String get loadSamplePlaylistHint;

  /// No description provided for @emptySamplePlaylistName.
  ///
  /// In en, this message translates to:
  /// **'XPlayer Demo'**
  String get emptySamplePlaylistName;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
