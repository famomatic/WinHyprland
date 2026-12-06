// Material Symbols 이름 -> 코드포인트. 글자 합자(ligature) 없이 바로 그리기 위해 쓴다. GPL-3.0
// 새 아이콘이 필요하면 MaterialSymbolsRounded[...].codepoints 파일에서 "이름 코드" 줄을 찾아 추가한다.
pragma Singleton
import QtQuick

QtObject {
    readonly property var map: ({
        "auto_awesome": 0xe65f, "apps": 0xe5c3, "grid_view": 0xe9b0, "search": 0xef7a,
        "memory": 0xe322, "memory_alt": 0xf7a3, "hard_drive": 0xf80e, "battery_full": 0xe1a5, "hourglass_top": 0xea5b, "humidity_percentage": 0xf87e, "wb_twilight": 0xe1c6, "water_drop": 0xe798, "storage": 0xe1db, "planner_review": 0xe694, "developer_board": 0xe30d,
        "pause": 0xe034, "play_arrow": 0xe037, "skip_next": 0xe044, "skip_previous": 0xe045, "music_note": 0xe405,
        "screenshot_region": 0xf7d2, "mic": 0xe31d, "mic_off": 0xe02b,
        "light_mode": 0xe518, "dark_mode": 0xe51c, "do_not_disturb_on": 0xf08f,
        "bluetooth": 0xe1a7, "bluetooth_connected": 0xe1a8,
        "lan": 0xeb2f, "settings_ethernet": 0xe8be, "wifi": 0xe63e,
        "signal_wifi_statusbar_not_connected": 0xf0ef, "signal_wifi_4_bar": 0xf065,
        "network_wifi_3_bar": 0xebe1, "network_wifi_2_bar": 0xebd6, "network_wifi_1_bar": 0xebe4,
        "signal_wifi_0_bar": 0xf0b0, "signal_cellular_alt": 0xe202, "vpn_lock": 0xe62f, "signal_wifi_off": 0xe1da,
        "volume_off": 0xe04f, "volume_mute": 0xe04e, "volume_down": 0xe04d, "volume_up": 0xe050,
        "notifications": 0xe7f5, "power_settings_new": 0xf8c7, "settings": 0xe8b8,
        "close": 0xe5cd, "check": 0xe668, "expand_more": 0xe5cf, "keyboard_arrow_down": 0xe313,
        "add": 0xe145, "arrow_drop_down": 0xe5c5, "arrow_drop_up": 0xe5c7, "bedtime": 0xf159, "bluetooth_disabled": 0xe1a9, "bolt": 0xea0b,
        "brightness_medium": 0xe1ae, "calendar_month": 0xebcc, "checklist": 0xe6b1, "chevron_left": 0xe5cb,
        "chevron_right": 0xe5cc, "delete": 0xe92e, "delete_sweep": 0xe16c, "headphones": 0xf01f,
        "keyboard": 0xe312, "lock": 0xe899, "logout": 0xe9ba, "mode_off_on": 0xf16f,
        "mouse": 0xe323, "notifications_active": 0xe7f7, "notifications_paused": 0xe7f8, "person": 0xf0d3,
        "phone_android": 0xf2db, "radio_button_checked": 0xe837, "radio_button_unchecked": 0xe836, "remove_done": 0xe9d3,
        "restart_alt": 0xf053, "timer": 0xe425, "timer_play": 0xf4ba, "expand_less": 0xe5ce,
        "wallpaper": 0xe1bc, "palette": 0xe40a, "brightness_low": 0xe1ad, "brightness_high": 0xe1ac,
        "info": 0xe88e, "warning": 0xf083, "error": 0xf8b6, "open_in_new": 0xe89e,
        "shuffle": 0xe043, "repeat": 0xe040, "repeat_one": 0xe041, "lyrics": 0xec0b,
        "home": 0xe9b2, "folder": 0xe2c7, "terminal": 0xeb8e, "image": 0xe3f4,
        "tune": 0xe429, "desktop_windows": 0xe30c, "dock_to_bottom": 0xf7e6, "keyboard_arrow_up": 0xe316,
        "edit": 0xf097,
        "browse_activity": 0xf8a5, "downloading": 0xf001, "push_pin": 0xf10d, "keep": 0xf027, "keep_off": 0xe6f9, "web_asset": 0xe069, "more_vert": 0xe5d4, "cancel": 0xe888,
        "select_window": 0xe6fa, "widgets": 0xe1bd, "rounded_corner": 0xe920, "dock": 0xf2e0, "toolbar": 0xe9f7, "task_alt": 0xe2e6,
        "neurology": 0xe10e, "translate": 0xe8e2, "swap_horiz": 0xe8d4, "content_copy": 0xe14d, "send": 0xe163, "smart_toy": 0xf06c, "key": 0xe73c, "arrow_upward": 0xe5d8,
        "sync": 0xe627, "cloud": 0xf15c, "sunny": 0xe81a, "rainy": 0xf176, "partly_cloudy_day": 0xf172, "partly_cloudy_night": 0xf174, "foggy": 0xe818, "weather_snowy": 0xe2cd,
        "thunderstorm": 0xebdb, "clear_night": 0xf159, "grain": 0xe3ea, "thermostat": 0xf076, "water_drop": 0xe798, "air": 0xefd8, "lock_open": 0xe898, "drag_indicator": 0xe945,
        "visibility_off": 0xe8f5, "arrow_back": 0xe5c4, "stop_circle": 0xef71, "auto_awesome_motion": 0xe661, "location_on": 0xf1db, "waving_hand": 0xe766,
        "colorize": 0xe3b8, "view_sidebar": 0xf114, "schedule": 0xefd6, "visibility": 0xe8f4, "arrow_forward": 0xe5c8, "folder_open": 0xe2c8, "check_circle": 0xf0be, "format_paint": 0xe243, "open_with": 0xe89f, "minimize": 0xe931, "touch_app": 0xe913,
        "sports": 0xea30, "sports_soccer": 0xea2f, "bookmark_heart": 0xf455, "leaderboard": 0xf20c, "calendar_today": 0xe935, "link": 0xe250, "image_search": 0xe43f, "live_tv": 0xe63a,
        "download": 0xf090, "today": 0xe8df, "shield": 0xe9e0, "sell": 0xf05b, "note_stack": 0xf562, "sticky_note_2": 0xf1fc, "public": 0xe80b, "graphic_eq": 0xe1b8,
        "person_pin": 0xe55a, "format_quote": 0xe244, "photo_library": 0xe413, "gps_fixed": 0xe55c, "fiber_manual_record": 0xe061, "screen_record": 0xf679, "document_scanner": 0xe5fa, "inventory_2": 0xe1a1,
        "drag_pan": 0xf71e, "menu": 0xe5d2, "frame_inspect": 0xf772, "crop_free": 0xe3c2, "view_day": 0xe8ed, "view_column": 0xe8ec, "swap_vert": 0xe8d5, "upload_file": 0xe9fc,
        "save": 0xe161, "star": 0xf09a
    })
    // 표에 없는 이름은 빈칸으로 둔다. 이름을 그대로 그리면 글꼴의 부분 합자("spark" -> spa 아이콘 + "rk")가 생겨 바가 깨진다
    function glyph(name) {
        if (!name) return ""
        const cp = map[name]
        if (cp === undefined) {
            console.warn("[end4] Icons.qml 에 없는 아이콘: " + name)
            return ""
        }
        return String.fromCharCode(cp)
    }
}
