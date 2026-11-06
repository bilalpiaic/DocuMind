# DocuMind - Start Here (Windows)

Follow the steps in order. Total time: about 10 minutes plus downloads.

## 1. Install two programs (once)

1. **Node.js LTS**: go to https://nodejs.org, download the "LTS" installer, run it, click Next until done.
2. **Python**: go to https://www.python.org/downloads/windows/, download Python 3.12 or 3.13, run it.
   **On the first screen, tick "Add python.exe to PATH"**, then click "Install Now".

Then **close all PowerShell windows** (so Windows notices the new programs).

## 2. Put the project in a short folder

If you have the zip file: right-click it, choose **Extract All**, and extract to `C:\dev` so the project ends up at `C:\dev\DocuMind`.
Avoid OneDrive, Desktop and Downloads folders.

## 3. Open PowerShell in the project folder

1. Open the `DocuMind` folder in File Explorer (you should see `README.md` and a `scripts` folder).
2. Click the address bar at the top, type `powershell`, press **Enter**.
   A blue window opens. This is your first PowerShell window.

## 4. Run the three commands

**Command 1 - setup (once, takes a few minutes).** Copy, paste, press Enter:

```
powershell -ExecutionPolicy Bypass -File scripts\setup.ps1
```

Wait for the green text `Setup complete.`

**Command 2 - start the backend.** In the same window:

```
powershell -ExecutionPolicy Bypass -File scripts\start-api.ps1
```

Leave this window open. It should say `Application startup complete`.

**Command 3 - start the website.** Open a **second** PowerShell window the same way as in step 3, then run:

```
powershell -ExecutionPolicy Bypass -File scripts\start-web.ps1
```

Leave it open. It should say `Ready`.

## 5. Open the app

- Website: http://localhost:3000
- Backend check: http://127.0.0.1:8000/health

## 6. What success looks like

- The website shows "Welcome to DocuMind" and two cards (Document Assistant, Screenshot Assistant).
- The top-right badge is **green: "Backend connected"**.
- http://127.0.0.1:8000/health shows: `{"status":"ok","service":"documind-api"}`

Upload buttons say "coming soon" on purpose. This first version only proves the pieces talk to each other.

To stop: click each PowerShell window and press **Ctrl+C**.
Next time, you only need Command 2 and Command 3.

## 7. If something fails, send back these 4 things

1. **Which step** failed (for example "step 2", "Command 1", "page shows red").
2. **A screenshot** or the full red text from the PowerShell window.
3. The output of these commands (copy the text):

```
node --version
py -0p
$PSVersionTable.PSVersion
```

4. If you could not even open or extract the zip: what you clicked and the exact message Windows showed (and the folder you extracted to).

Common quick fixes are in the "Troubleshooting" section of `README.md`.
