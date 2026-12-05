# Observatory Safety Monitor & Roof Control

A collection of PowerShell automation, monitoring, and bridge scripts designed to interface with an ESP32-based observatory safety monitor and motorized roll-off roof controller over a local network, integrating directly with **N.I.N.A. (Nighttime Imaging 'N' Astronomy)** via the **ASCOM Generic File Safety Monitor**.

Run these scripts on the main observing computer. In this observatory setup, a **Mele Quieter 4C** mini PC connected to the rig runs N.I.N.A. The interactive control and live status scripts auto-start in visible PowerShell windows on login (and can also be launched manually from custom desktop shortcuts) for quick manual roof control and real-time feedback, while the safety bridge script runs silently in the background to feed N.I.N.A.'s safety monitor.

---

## Scripts Overview

### 1. Interactive Control Panel (`SafetyMonitorControl.ps1`)
An interactive, menu-driven CLI utility that allows you to manually send commands to your ESP32 controller and query live diagnostic metrics.

* **Features:**
  * **System Mode Control:** Toggle the system state between `ACTIVE` (`/active`) and `IDLE` (`/idle`).
  * **Roof Automation:** Manually trigger open (`/open`) and close (`/close`) sequences.
  * **Live Diagnostics:** Query the full status endpoint (`/status`) to view system state, emergency triggers, roof closed state, rain sensor, AC power status, and individual Weather Underground station statuses (`wet`, `dry`, or `unavailable`).
  * **Visual Feedback:** Color-coded terminal interface for quick status recognition (green for active/safe/dry, yellow for unavailable/warnings, red for wet/alerts).

### 2. Status Poller & Heartbeat Client (`ObservatoryMonitor.ps1`)
A live monitoring script that runs continuously in a terminal window to poll system status and maintain a periodic heartbeat link with the ESP32 watchdog timer.

* **Features:**
  * **Periodic Polling:** Queries the ESP32 `/status` endpoint every 10 seconds (configurable) and displays system state, roof position, rain sensor, AC power, and monitored Weather Underground station states.
  * **Heartbeat Mechanism:** Sends a keep-alive `/ping` request to the ESP32 every 60 seconds (well within the 5-minute watchdog timeout).
  * **Emergency & Fault Detection:** Automatically flags and highlights critical system warnings such as active emergencies, failure reasons, Weather Underground station alerts, or max-retry fatal aborts.

### 3. N.I.N.A. / ASCOM Safety Bridge (`SafetyBridge.ps1`)
A lightweight background script that bridges the ESP32 `/status` JSON endpoint to the **ASCOM Generic File Safety Monitor** driver used by N.I.N.A.

* **Features:**
  * **Continuous Status Translation:** Polls `/status` every 10 seconds and writes `SAFE` or `UNSAFE` to `C:\ObservatoryScripts\safety_status.txt`.
  * **Fail-Safe Default:** Writes `UNSAFE` whenever `emergency` is `true`, `aborted` is `true`, or the ESP32 cannot be reached over the network.
  * **Silent Execution:** Designed to run hidden at user login without cluttering the desktop with an extra terminal window.

### 4. End-of-Session Roof Closure Script (`CloseRoof.ps1`)
A minimal, non-interactive script intended to be called automatically by N.I.N.A. at the end of an imaging sequence to trigger roof closure:

```powershell
# --- Configuration ---
$EspIp = "192.168.8.153"

Invoke-RestMethod -Uri "http://$EspIp/close" -Method Get -TimeoutSec 5
```

---

## Configuration

All scripts are configured to target the ESP32 static IP address `192.168.8.153`. If you ever reassign the controller's IP address on your local network, update the `$EspIp` variable at the top of each script:

```powershell
$EspIp = "192.168.8.153"
```

Ensure all scripts and custom icon files are saved in `C:\ObservatoryScripts\`:
* `C:\ObservatoryScripts\SafetyMonitorControl.ps1`
* `C:\ObservatoryScripts\ObservatoryMonitor.ps1`
* `C:\ObservatoryScripts\SafetyBridge.ps1`
* `C:\ObservatoryScripts\CloseRoof.ps1`
* `C:\ObservatoryScripts\Control3.ico`
* `C:\ObservatoryScripts\Monitor3.ico`
* `C:\ObservatoryScripts\safety_status.txt` *(created/updated automatically by `SafetyBridge.ps1`)*

---

## Requirements

* **Operating System:** Windows 10/11 with Windows PowerShell 5.1+ or PowerShell 7+.
* **ASCOM Software:** ASCOM Platform and **ASCOM Safety Monitor Drivers** (includes the *Generic File Safety Monitor* driver).
* **Imaging Software:** N.I.N.A. (Nighttime Imaging 'N' Astronomy).
* **Network:** Local network connectivity between the observatory PC and the ESP32 controller at `192.168.8.153`.

---

## Desktop Shortcuts & Custom Icons Setup

You can place custom desktop shortcuts using `Control3.ico` and `Monitor3.ico` so you can manually launch or reopen either terminal window at any time:

### 1. Create the Observatory Control Shortcut (`Control3.ico`)
1. Save `Control3.ico` into `C:\ObservatoryScripts\`.
2. Right-click an empty space on your **Desktop** and select **New > Shortcut**.
3. In **Type the location of the item**, enter:
   ```cmd
   powershell.exe -NoExit -ExecutionPolicy Bypass -File "C:\ObservatoryScripts\SafetyMonitorControl.ps1"
   ```
4. Click **Next**, name the shortcut **Observatory Control**, and click **Finish**.
5. Right-click the new **Observatory Control** shortcut, select **Properties**, and go to the **Shortcut** tab.
6. Click **Change Icon...**, browse to `C:\ObservatoryScripts\Control3.ico`, select it, and click **OK**.
7. Ensure **Run** is set to **Normal window**, then click **OK**.

### 2. Create the Observatory Monitor Shortcut (`Monitor3.ico`)
1. Save `Monitor3.ico` into `C:\ObservatoryScripts\`.
2. Right-click an empty space on your **Desktop** and select **New > Shortcut**.
3. In **Type the location of the item**, enter:
   ```cmd
   powershell.exe -NoExit -ExecutionPolicy Bypass -File "C:\ObservatoryScripts\ObservatoryMonitor.ps1"
   ```
4. Click **Next**, name the shortcut **Observatory Monitor**, and click **Finish**.
5. Right-click the new **Observatory Monitor** shortcut, select **Properties**, and go to the **Shortcut** tab.
6. Click **Change Icon...**, browse to `C:\ObservatoryScripts\Monitor3.ico`, select it, and click **OK**.
7. Ensure **Run** is set to **Normal window**, then click **OK**.

---

## Setup & Auto-Start Instructions

### 1. Allow Local PowerShell Script Execution
If you have not already enabled local scripts on the observatory PC, open PowerShell and run:

```powershell
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### 2. Auto-Start Visible Scripts (`ObservatoryMonitor.ps1` & `SafetyMonitorControl.ps1`)
To launch the live status monitor and interactive control panel in visible PowerShell windows upon login:

1. Press `Win + R`, type `taskschd.msc`, and press **Enter**.
2. Click **Create Task...** in the right-hand Actions pane.
3. **General Tab:** Name the task (e.g., `ObservatoryMonitor`) and select **Run only when user is logged on**.
4. **Triggers Tab:** Click **New...**, set **Begin the task** to **At log on**, choose your user account, and click **OK**.
5. **Actions Tab:** Click **New...**, set **Action** to **Start a program**, enter `powershell.exe` in **Program/script**, and enter the following in **Add arguments (optional)**:
   ```cmd
   -NoExit -ExecutionPolicy Bypass -File "C:\ObservatoryScripts\ObservatoryMonitor.ps1"
   ```
6. Repeat the process to create a second task for `SafetyMonitorControl.ps1` using:
   ```cmd
   -NoExit -ExecutionPolicy Bypass -File "C:\ObservatoryScripts\SafetyMonitorControl.ps1"
   ```

### 3. Auto-Start `SafetyBridge.ps1` Silently (No Open Window)
Configure `SafetyBridge.ps1` in Windows Task Scheduler so it runs hidden in the background upon login:

1. Open **Task Scheduler** (`taskschd.msc`) and click **Create Task...**.
2. **General Tab:**
   * Name the task `ObservatorySafetyBridge`.
   * Select **Run only when user is logged on**.
3. **Triggers Tab:**
   * Click **New...**, set **Begin the task** to **At log on**, select your user account, and click **OK**.
4. **Actions Tab:**
   * Click **New...** and leave **Action** set to **Start a program**.
   * **Program/script:** `powershell.exe`
   * **Add arguments (optional):**
     ```cmd
     -WindowStyle Hidden -ExecutionPolicy Bypass -File "C:\ObservatoryScripts\SafetyBridge.ps1"
     ```
   * Click **OK**.
5. **Conditions Tab:** Uncheck **Start the task only if the computer is on AC power** if applicable, then click **OK** to save.
6. Right-click the task and select **Run** to start it immediately, then confirm `C:\ObservatoryScripts\safety_status.txt` is created and populated with `SAFE` or `UNSAFE`.

---

## Setting Up the Safety Monitor in N.I.N.A.

### 1. Install and Configure the ASCOM Generic File Safety Monitor
1. Download and install the **ASCOM Safety Monitor Drivers** package (which includes **Generic File Safety Monitor**) from the ASCOM Standards website.
2. Open **N.I.N.A.** and navigate to **Equipment > Safety Monitor**.
3. Select **Generic File Safety Monitor** from the dropdown list and click the **Settings (gears)** icon to open **GenericFile Setup**.
4. Configure two rules pointing to `C:\ObservatoryScripts\safety_status.txt`:
   * **Safe Rule:**
     * **Event type:** `Safe`
     * **File to monitor:** `C:\ObservatoryScripts\safety_status.txt`
     * **Trigger:** `SAFE`
     * **Monitor interval [minutes]:** `1` *(or lowest supported interval)*
     * **Unsafe Delay [minutes]:** `0`
     * Ensure **Active** is checked, then click **Add** (or update the existing `Safe` row).
   * **Unsafe Rule:**
     * **Event type:** `Unsafe`
     * **File to monitor:** `C:\ObservatoryScripts\safety_status.txt`
     * **Trigger:** `UNSAFE`
     * **Monitor interval [minutes]:** `1`
     * **Unsafe Delay [minutes]:** `0`
     * Ensure **Active** is checked, then click **Add** (or update the existing `Unsafe` row).
5. Click **OK** to save the driver configuration.
6. Click **Connect** in N.I.N.A. and verify that **Is Safe** turns green when `safety_status.txt` reports `SAFE`.

### 2. Configure N.I.N.A. Safety Actions & Sequencer Workflows
1. **Safety Actions (`Options > Safety Monitor`):**
   * Enable automatic mount parking and sequence abort actions when the safety monitor transitions to `Unsafe` so the telescope parks safely before or as the ESP32 closes the roof.
2. **Pre-Session Check (Sequence Startup):**
   * Switch the ESP32 to `ACTIVE` mode (`http://192.168.8.153/active`) before opening the roof (`http://192.168.8.153/open`).
   * Add a **Wait Until Safe** instruction in N.I.N.A.'s **Advanced Sequencer** before slewing or starting exposures.
3. **During Imaging:**
   * Add a **Loop While Safe** condition to your target/exposure loop so N.I.N.A. immediately halts exposures if the safety monitor reports `Unsafe`.
4. **End-of-Session Roof Closure (Sequence End):**
   * Save your dedicated roof-closure script at `C:\ObservatoryScripts\CloseRoof.ps1`:
     ```powershell
     # --- Configuration ---
     $EspIp = "192.168.8.153"

     Invoke-RestMethod -Uri "http://$EspIp/close" -Method Get -TimeoutSec 5
     ```
   * In N.I.N.A.'s **Advanced Sequencer** **End** area (after stopping guiding, warming the camera, and parking the mount so the optical tube is safely clear of the roof), add an **External Script** instruction to execute `CloseRoof.ps1`:
     ```cmd
     powershell.exe -WindowStyle Hidden -ExecutionPolicy Bypass -File "C:\ObservatoryScripts\CloseRoof.ps1"
     ```
   * Once the roof is confirmed closed, optionally send a request to `http://192.168.8.153/idle` to return the ESP32 safety monitor to standby mode.