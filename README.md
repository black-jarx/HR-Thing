# HR Things — Native Flutter HR Dashboard

A modern, responsive, cross-platform HR management app built with **Flutter**, **Material 3**, **Material Symbols Icons**, and local **SQLite** storage (`sqflite` on mobile + `sqflite_common_ffi` on Windows/Linux/macOS desktop).

## Included Features

- **Dashboard Overview** — Real-time KPI cards (headcount, present today, pending leaves, monthly payroll), attendance breakdown bar chart, department distribution, quick actions, and recent activity feed.
- **Employees Directory** — Full CRUD (add, edit, delete, inspect profile), live search, department & status filters, base salary, contact info, and hire dates.
- **Presence & Attendance** — Date-based daily roll call, one-tap status toggles (`Present`, `Remote`, `Late`, `Absent`, `On Leave`), check-in/check-out times, bulk "Mark All Present", and attendance rate tracking.
- **Payroll & Salaries** — Monthly payroll generator from active employees, editable bonuses & deductions, status workflow (`Pending`, `Approved`, `Paid`), itemized payslip modal, and CSV export.
- **Leave Management** — Submit, review, approve, or reject employee leave requests (`Annual`, `Sick`, `Unpaid`, `Remote`, `Emergency`) with automatic balance summaries.
- **Departments & Settings** — Add/delete departments with live headcount & salary totals, Dark/Light theme toggle (saved in SQLite), currency switcher (`USD`, `EUR`, `GBP`, `IQD`), company name setting, CSV export, and demo-data reset.
- **Responsive Design** — Persistent sidebar (`NavigationRail`) & wide data tables on PC/desktop (`>= 650px`), bottom navigation bar & touch-friendly cards on smartphones.

## Build Windows 64-bit `.exe` via GitHub Actions (No Local Tools Needed)

This project includes `.github/workflows/build_windows.yml` to compile the 64-bit Windows `.exe` automatically on GitHub's `windows-latest` runner:

1. Create a new GitHub repository and push the contents of `hr_pulse_app/` (including the hidden `.github/workflows/build_windows.yml` file).
2. Open the **Actions** tab on GitHub — the **Build Windows 64-bit EXE** workflow starts automatically on push (or click **Run workflow** manually).
3. When it finishes, download the **`hr_pulse_app-windows-x64`** artifact (`hr_pulse_app_windows_x64.zip`).
4. Extract the zip and run `hr_pulse_app.exe` (keep all `.dll` files and the `data` folder next to it).

## Compile Locally on Windows 64-bit

1. **Prerequisites** (on Windows 10/11 64-bit):
   - [Flutter SDK](https://docs.flutter.dev/get-started/install/windows) (`3.19+`) added to `PATH`.
   - **Visual Studio 2022** with the **Desktop development with C++** workload installed.
2. **One-click build**:
   - Extract this ZIP folder, then double-click `build_windows.bat`.
   - Output: `build\windows\x64\runner\Release\hr_pulse_app.exe`

## Run on Android / Smartphone

```bash
flutter create --platforms=android,ios .
flutter pub get
flutter run
```

## Local Database Location

All data is stored locally in `hr_pulse.db` inside your OS application support directory (`path_provider`). You can inspect the exact path anytime inside **Settings → Local SQLite Database**.
