# Setting up the team leaderboard

The trainer works without this. These steps switch on the online leaderboard so your players see each other's scores. It takes about 10 minutes, and the free Supabase plan is enough.

## 1. Create the database

1. Go to supabase.com and sign up. Signing in with GitHub works.
2. Click New project. Name it rotation-trainer, make up a database password (you won't need it again) and pick the region closest to you, for example East US. Click Create new project and wait a minute or two while it starts.
3. In the left menu, open SQL Editor and click New query. Paste everything from supabase.sql in this repository and click Run. You should see "Success. No rows returned."

## 2. Copy two values

Click Connect at the top of the project page, or open Project Settings and then API Keys. Copy:

- the Project URL, which looks like https://abcdefghijklmnop.supabase.co
- the publishable key, which starts with sb_publishable_ (if your project only shows an anon key, use that one)

Never put the secret key or the service_role key in the app. Those can change or delete anything.

## 3. Put them in config.js

In your GitHub repository, open config.js and click the pencil icon. Paste the two values between the quotes and click Commit changes. GitHub Pages updates in about a minute.

## 4. Send the link to your players

Open the trainer and tap Coach mode. On the Roster page, set your starters under Lineup, then tap Share with players. Keep the suggested team code or type your own (the random ending keeps strangers out), make the link and send it to your team chat.

When a player opens the link, the trainer joins your team and fills in your starters' first names. The first time a player opens the Leaderboard tab, they type the name their teammates will see.

## How scoring works

- Every finished game adds XP. The Season XP board adds it up for each player, this week or all time.
- Each game has a best-score board for each system (5-1, 6-2 and 4-2).
- The daily challenge gives everyone on the same team code the same 10 items that day, as long as they have the same system and libero setting. Only each player's first try counts.
- Scores made without a connection stay on the phone and post when it is back online.

## Keeping it tidy

- To remove a rude or wrong name, open SQL Editor and run the delete query at the bottom of supabase.sql with your team code and that name.
- To start a new season, run the team wipe query from the same place.
- Supabase pauses free projects after about a week with very little activity. Players opening the app counts as activity. If it pauses over a break, open the project in Supabase and restore it.

## Privacy

Players type a first name and last initial. There are no accounts, emails or passwords. A team's board can only be read by someone who knows the team code, and the app can add scores but cannot read the raw table or change anything.
