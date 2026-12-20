# Privacy principles

These are the design requirements NearUs is being built to. Each one is verified in Phase 4 (privacy and security testing) before it is presented to users as fact.

1. **You decide who sees your location.** Only people you have explicitly connected with and approved can see it.
2. **You can stop at any time.** Pausing sharing stops publishing new coordinates immediately. Revoking a connection removes that person's access permanently.
3. **No trail.** Only your most recent location is stored. NearUs does not keep a history of where you have been.
4. **Honest freshness.** Every location shows when it was last updated. An old location is never presented as live.
5. **Background location is opt-in.** It is requested only when needed, with an explanation, and runs as a visible Android foreground service.
6. **Private messages** are readable only by the two people in a conversation, enforced in the database.
7. **Your account is yours.** You can delete your account and its data from the app.

Enforcement is done with PostgreSQL Row Level Security, not by trusting the app. The app only ever holds the public anon key.
