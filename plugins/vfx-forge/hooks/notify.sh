#!/bin/sh
# tells the user a VFX Forge permission prompt is waiting in Studio; never fails
title="VFX Forge"
body="Approve the VFX Forge permission prompt in Roblox Studio."

# the hook's stdin is not needed
cat >/dev/null 2>&1 || true

case "$(uname -s 2>/dev/null)" in
  Linux*)
    command -v notify-send >/dev/null 2>&1 && notify-send "$title" "$body" >/dev/null 2>&1
    ;;
  Darwin*)
    command -v osascript >/dev/null 2>&1 &&
      osascript -e "display notification \"$body\" with title \"$title\"" >/dev/null 2>&1
    ;;
  MINGW* | MSYS* | CYGWIN*)
    command -v powershell.exe >/dev/null 2>&1 &&
      powershell.exe -NoProfile -NonInteractive -Command "
        [Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
        \$xml = [Windows.UI.Notifications.ToastNotificationManager]::GetTemplateContent([Windows.UI.Notifications.ToastTemplateType]::ToastText02)
        \$text = \$xml.GetElementsByTagName('text')
        \$text.Item(0).AppendChild(\$xml.CreateTextNode('$title')) | Out-Null
        \$text.Item(1).AppendChild(\$xml.CreateTextNode('$body')) | Out-Null
        \$toast = [Windows.UI.Notifications.ToastNotification]::new(\$xml)
        [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier('{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\\WindowsPowerShell\\v1.0\\powershell.exe').Show(\$toast)
      " >/dev/null 2>&1
    ;;
esac

exit 0
