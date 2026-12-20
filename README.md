# Echo Log

A small web app that logs Rogue Echo Bike workouts over Bluetooth.

The Echo Bike V3 console speaks the standard Bluetooth Fitness Machine Service (FTMS). Echo Log connects to it from the browser, records power, cadence, speed, distance, calories and heart rate once a second, and keeps a ride history with charts, laps, best efforts and records.

- **iPhone:** open the site in a Web Bluetooth browser app (Bluefy or WebBLE). Safari can't use Bluetooth.
- **PC:** Chrome or Edge.
- **Data:** stays in the browser on the device. Export a backup from Settings.
- **Exports:** TCX (Strava, Intervals.icu, Garmin Connect) and CSV.
- **Apple Health:** "Send to Apple Health" copies the ride to the clipboard and opens the iPhone share sheet, where you pick an Apple Shortcut that logs a workout. (WebBLE can't open `shortcuts://` links, so the app no longer uses them.) Setup steps are in the app's Settings.
- **Demo:** "Try the demo bike" runs a simulated bike through the same FTMS parser.
- **Ghost race:** tap "Ghost" under the ride status to race your last ride, your best ride, or any saved ride, on distance or calories. The live power chart shows you and the ghost in two colours, and the ride summary shows who won.
- **Heart-rate zones:** set your max heart rate (or your age) in Settings. The heart-rate tile shows your zone live, and each ride summary shows time in zones 1 to 5.
- **Workouts:** tap "Workout" under the ride status for 40 MIN FOR FAT FUCK (5 min warm-up, 30 min held at 60–70% of max heart rate with a live zone guide and a beep after 20 s out of zone, 5 min cool-down; the ride summary shows time in zone), Tabata, 30/30, 1 on 1 off, EMOM (every minute on the minute) calories, or your own intervals. A 10 s count-in, beeps on every change, and a "Work" tab in the ride summary with one row per round.
- **Benchmarks:** in the Workout list: 10, 50 and 100 cal for time, 1 km and 5 km for time, max calories in 1 min, max distance in 10 min. Personal bests show live and on the Records tab. Demo rides are not counted.
- **Goal, streaks and calendar:** set a weekly goal (rides, minutes or kcal) in Settings. History shows this week against the goal, weeks on goal in a row, your day streak, and a calendar of minutes ridden each day. Demo rides are not counted.
- **Heart stats:** a live heart-rate graph with zone lines, max heart rate on the tile, and per ride: watts per beat (avg watts ÷ avg bpm), drift (how much heart rate rose against watts from the first half to the second) and training load (Edwards TRIMP: minutes × zone number). History shows weekly training load and watts per beat ride by ride.
- **Stats screen:** swipe left on the Ride screen (or tap "Stats", or the right arrow key on a computer). Live watts, RPM and heart rate stay on top; below: burn rate (kcal per minute) and what you're on pace for, watts per kg (set body weight in Settings), Normalised Power and Variability, a power curve against your all-time best, sprints (or workout rounds) and fade, push vs spin (torque and a watts-by-RPM scatter with the fan curve), fitness, fatigue and form, best 1- and 5-minute watts by month, and a lifetime odometer with milestones. While riding, a banner and beep mark a new best 1- or 5-minute power.
- **Looks:** Matrix (green on black with digital rain), Steampunk (brass, copper, parchment and slowly turning gears), Art Deco (a 1950s city under the sea: gold frames with cut corners, neon numbers, light shafts and rising bubbles), Bedside monitor (black screen, coloured vital-sign numbers, an ECG trace paced by your heart rate and a pulse wave paced by your cadence, a beep on each heartbeat and a flashing HR HIGH alarm in zone 5) or Classic, in Settings › Look. Tap the trace to mute the heartbeat beep. Settings › Background: Live RPM (your cadence, big and faint, over every screen while the bike is connected; the default), Animation (the look's own background) or Off. Art Deco embeds two free fonts under the SIL Open Font License: Limelight (Sorkin Type) and Big Shoulders Display (The Big Shoulders Project Authors).
- **Colour scales:** split tables are coloured like Excel's colour scales: green where a split beat the ride average, red where it fell short, stronger the further off; heart rate takes its zone colour. Switch off in Settings.
- **Printable report:** "Printable report" on a ride shows it as an A4 page (totals, heart rate, charts, best efforts, splits, notes). On a computer, "Print or save as PDF" saves it.
- **PDFs on a Windows PC (`kubik/`):** `make-reports.ps1` (double-click `make-reports.cmd`) takes Echo Log backups or single-ride JSON files from `inbox\`, keeps one JSON per ride in `rides\json\` and prints one PDF per ride to `rides\pdf\` with Microsoft Edge. It needs `index.html` in the same folder. Only built-in Windows tools; nothing is deleted.

Single file (`index.html`), no build step, no external libraries.
