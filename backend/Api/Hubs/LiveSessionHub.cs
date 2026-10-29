using API.Services.Interfaces;
using Microsoft.AspNetCore.SignalR;

namespace API.Hubs;

public sealed class LiveSessionHub : Hub
{
	private readonly ILiveSessionService _sessions;

	public LiveSessionHub(ILiveSessionService sessions) => _sessions = sessions;

	public async Task JoinSession(string pin)
	{
		if (string.IsNullOrWhiteSpace(pin)) return;

		// Clients may reconnect after the host ends the session. At that point
		// there is no live group to join, so treat the stale PIN as a no-op.
		var session = await _sessions.GetSessionByPinAsync(pin.Trim());
		if (session == null) return;

		await Groups.AddToGroupAsync(Context.ConnectionId, GroupName(session.Id));
	}

	public static string GroupName(int sessionId) => $"live-session:{sessionId}";
}
