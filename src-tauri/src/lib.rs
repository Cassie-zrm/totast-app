use std::process::Command;
use std::time::Duration;
use tauri::Manager;
use tauri_plugin_notification::NotificationExt;

#[tauri::command]
fn schedule_wake_reminder(app: tauri::AppHandle, id: String, title: String, remind_at: String, daily: bool) -> Result<(), String> {
    #[cfg(target_os = "windows")]
    {
        let exe = std::env::current_exe().map_err(|e| e.to_string())?;
        let safe_id: String = id.chars().filter(|c| c.is_ascii_alphanumeric() || *c == '-').collect();
        let encoded_title = title.encode_utf16().map(|v| format!("{:04x}", v)).collect::<String>();
        let trigger = if daily { format!("New-ScheduledTaskTrigger -Daily -At ([datetime]'{}')", remind_at) } else { format!("New-ScheduledTaskTrigger -Once -At ([datetime]'{}')", remind_at) };
        let script = format!("$a=New-ScheduledTaskAction -Execute '{}' -Argument '--reminder {}';$t={};$s=New-ScheduledTaskSettingsSet -WakeToRun -StartWhenAvailable;Register-ScheduledTask -TaskName 'Totast-{}' -Action $a -Trigger $t -Settings $s -Force | Out-Null", exe.display(), encoded_title, trigger, safe_id);
        let status = Command::new("powershell.exe").args(["-NoProfile", "-NonInteractive", "-WindowStyle", "Hidden", "-Command", &script]).status().map_err(|e| e.to_string())?;
        if !status.success() { return Err("Windows 提醒任务创建失败".into()); }
    }
    let _ = app;
    Ok(())
}

#[cfg_attr(mobile, tauri::mobile_entry_point)]
pub fn run() {
    tauri::Builder::default()
        .plugin(tauri_plugin_notification::init())
        .invoke_handler(tauri::generate_handler![schedule_wake_reminder])
        .setup(|app| {
            let args: Vec<String> = std::env::args().collect();
            if let Some(pos) = args.iter().position(|arg| arg == "--reminder") {
                if let Some(encoded) = args.get(pos + 1) {
                    let units: Vec<u16> = encoded.as_bytes().chunks(4).filter_map(|c| std::str::from_utf8(c).ok()).filter_map(|s| u16::from_str_radix(s, 16).ok()).collect();
                    let title = String::from_utf16_lossy(&units);
                    app.notification().builder().title("Totast 提醒").body(title).show()?;
                }
                let app_handle = app.handle().clone();
                std::thread::spawn(move || {
                    std::thread::sleep(Duration::from_millis(1500));
                    app_handle.exit(0);
                });
            } else if let Some(window) = app.get_webview_window("main") {
                window.show()?;
                window.set_focus()?;
            }
            Ok(())
        })
        .run(tauri::generate_context!())
        .expect("error while running Totast");
}
