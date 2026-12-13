# Giveaway registrations

## What will be built
- Show active giveaways prominently on the landing page and open a detail page when selected.
- Display the prize, requirements, optional image, registration period, giveaway date, and registered Roblox usernames.
- Let signed-in users register a Roblox username, TikTok username, and phone number. Reuse the existing Trade sign-in flow; each account may register once per giveaway.
- Expand Admin → Giveaway so the owner can edit the requirements, optional image, registration opening/closing times, and giveaway date; see all entrant details and copy the Roblox username list.

## Privacy and validation
- Public visitors see Roblox usernames only. Phone numbers and TikTok usernames stay private to the entrant and admins.
- Enforce account ownership, one entry per account per giveaway, and the registration time window in the database—not only in the page.
- Add tests for registration window boundaries and the one-entry rule.

## Technical approach
- Extend the existing giveaway records additively; add protected registration storage and a narrowly scoped public view that exposes only giveaway ID and Roblox username.
- Use existing authentication and image-upload patterns. Keep existing giveaway records and the existing landing-page link hub intact.