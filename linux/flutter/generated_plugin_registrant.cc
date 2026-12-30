//
//  Generated file. Do not edit.
//

// clang-format off

#include "generated_plugin_registrant.h"

#include <desktop_multi_window/desktop_multi_window_plugin.h>
#include <file_selector_linux/file_selector_plugin.h>
#include <flutter_desktop_lyrics/flutter_desktop_lyrics_plugin.h>
#include <flutter_desktop_tray/flutter_tray_plugin.h>
#include <flutter_secure_storage_linux/flutter_secure_storage_linux_plugin.h>
#include <irondash_engine_context/irondash_engine_context_plugin.h>
#include <linux_directory_access/linux_directory_access_plugin.h>
#include <mobile_storage_listener/mobile_storage_listener_plugin.h>
#include <pasteboard/pasteboard_plugin.h>
#include <screen_retriever_linux/screen_retriever_linux_plugin.h>
#include <super_native_extensions/super_native_extensions_plugin.h>
#include <url_launcher_linux/url_launcher_plugin.h>
#include <vynody_video_player_linux/vynody_video_player_linux_plugin.h>
#include <window_manager/window_manager_plugin.h>

void fl_register_plugins(FlPluginRegistry* registry) {
  g_autoptr(FlPluginRegistrar) desktop_multi_window_registrar =
      fl_plugin_registry_get_registrar_for_plugin(registry, "DesktopMultiWindowPlugin");
  desktop_multi_window_plugin_register_with_registrar(desktop_multi_window_registrar);
  g_autoptr(FlPluginRegistrar) file_selector_linux_registrar =
      fl_plugin_registry_get_registrar_for_plugin(registry, "FileSelectorPlugin");
  file_selector_plugin_register_with_registrar(file_selector_linux_registrar);
  g_autoptr(FlPluginRegistrar) flutter_desktop_lyrics_registrar =
      fl_plugin_registry_get_registrar_for_plugin(registry, "FlutterDesktopLyricsPlugin");
  flutter_desktop_lyrics_plugin_register_with_registrar(flutter_desktop_lyrics_registrar);
  g_autoptr(FlPluginRegistrar) flutter_desktop_tray_registrar =
      fl_plugin_registry_get_registrar_for_plugin(registry, "FlutterTrayPlugin");
  flutter_tray_plugin_register_with_registrar(flutter_desktop_tray_registrar);
  g_autoptr(FlPluginRegistrar) flutter_secure_storage_linux_registrar =
      fl_plugin_registry_get_registrar_for_plugin(registry, "FlutterSecureStorageLinuxPlugin");
  flutter_secure_storage_linux_plugin_register_with_registrar(flutter_secure_storage_linux_registrar);
  g_autoptr(FlPluginRegistrar) irondash_engine_context_registrar =
      fl_plugin_registry_get_registrar_for_plugin(registry, "IrondashEngineContextPlugin");
  irondash_engine_context_plugin_register_with_registrar(irondash_engine_context_registrar);
  g_autoptr(FlPluginRegistrar) linux_directory_access_registrar =
      fl_plugin_registry_get_registrar_for_plugin(registry, "LinuxDirectoryAccessPlugin");
  linux_directory_access_plugin_register_with_registrar(linux_directory_access_registrar);
  g_autoptr(FlPluginRegistrar) mobile_storage_listener_registrar =
      fl_plugin_registry_get_registrar_for_plugin(registry, "MobileStorageListenerPlugin");
  mobile_storage_listener_plugin_register_with_registrar(mobile_storage_listener_registrar);
  g_autoptr(FlPluginRegistrar) pasteboard_registrar =
      fl_plugin_registry_get_registrar_for_plugin(registry, "PasteboardPlugin");
  pasteboard_plugin_register_with_registrar(pasteboard_registrar);
  g_autoptr(FlPluginRegistrar) screen_retriever_linux_registrar =
      fl_plugin_registry_get_registrar_for_plugin(registry, "ScreenRetrieverLinuxPlugin");
  screen_retriever_linux_plugin_register_with_registrar(screen_retriever_linux_registrar);
  g_autoptr(FlPluginRegistrar) super_native_extensions_registrar =
      fl_plugin_registry_get_registrar_for_plugin(registry, "SuperNativeExtensionsPlugin");
  super_native_extensions_plugin_register_with_registrar(super_native_extensions_registrar);
  g_autoptr(FlPluginRegistrar) url_launcher_linux_registrar =
      fl_plugin_registry_get_registrar_for_plugin(registry, "UrlLauncherPlugin");
  url_launcher_plugin_register_with_registrar(url_launcher_linux_registrar);
  g_autoptr(FlPluginRegistrar) vynody_video_player_linux_registrar =
      fl_plugin_registry_get_registrar_for_plugin(registry, "VynodyVideoPlayerLinuxPlugin");
  vynody_video_player_linux_plugin_register_with_registrar(vynody_video_player_linux_registrar);
  g_autoptr(FlPluginRegistrar) window_manager_registrar =
      fl_plugin_registry_get_registrar_for_plugin(registry, "WindowManagerPlugin");
  window_manager_plugin_register_with_registrar(window_manager_registrar);
}
