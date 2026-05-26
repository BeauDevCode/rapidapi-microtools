local NotificationController = {}

function NotificationController.Init()
	print("[Notifications] Controller initialized.")
end

function NotificationController.Show(message, payload)
	print("[Notification]", message, payload or "")
end

return NotificationController

