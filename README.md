<div align="center">

<img src="TutoringPlatform/Content/logo.svg" width="72" alt="Mintor logo" />

# Mintor

**An online tutoring platform where students find tutors, book sessions and pay from a wallet, tutors run their schedule, and staff keep it all running.**

![ASP.NET Web Forms](https://img.shields.io/badge/ASP.NET-Web%20Forms-512BD4?logo=dotnet&logoColor=white)
![.NET Framework 4.8](https://img.shields.io/badge/.NET%20Framework-4.8-512BD4)
![C#](https://img.shields.io/badge/C%23-239120?logo=csharp&logoColor=white)
![SQL Server](https://img.shields.io/badge/SQL%20Server-LocalDB-CC2927?logo=microsoftsqlserver&logoColor=white)

<img src="docs/screenshots/landing.png" alt="Mintor start page" width="900" />

</div>

---

## Overview

Mintor is a full-stack web application built with ASP.NET Web Forms and SQL Server. It has three kinds of users, each with their own area of the site:

- **Students** browse courses, find a tutor, book and pay for sessions, rate them and raise disputes.
- **Tutors** set their weekly availability, create and run sessions, track attendance and see their earnings.
- **Staff** (Support Agents, Team Leads and an Admin) verify tutor documents, approve teaching requests, resolve disputes and read platform reports.

The business rules live in the database: 22 tables and over 100 stored procedures, views and functions handle booking, refunds, commissions, scheduling conflicts and permissions, so the web layer stays thin.

## Screenshots

| Student home | Find a tutor |
| :---: | :---: |
| <img src="docs/screenshots/student-home.png" alt="Student home" /> | <img src="docs/screenshots/find-tutor.png" alt="Find a tutor" /> |
| **Wallet** | **Learning progress** |
| <img src="docs/screenshots/wallet.png" alt="Wallet" /> | <img src="docs/screenshots/my-learning.png" alt="My learning" /> |
| **Tutor schedule** | **Tutor performance** |
| <img src="docs/screenshots/tutor-schedule.png" alt="Tutor schedule" /> | <img src="docs/screenshots/tutor-performance.png" alt="Tutor performance" /> |
| **Staff dashboard** | **Revenue report** |
| <img src="docs/screenshots/staff-dashboard.png" alt="Staff dashboard" /> | <img src="docs/screenshots/revenue-report.png" alt="Revenue report" /> |

<details>
<summary>More screenshots</summary>

| Log in | Tutor availability | Team workload |
| :---: | :---: | :---: |
| <img src="docs/screenshots/login.png" alt="Log in" /> | <img src="docs/screenshots/tutor-availability.png" alt="Availability" /> | <img src="docs/screenshots/team-workload.png" alt="Team workload" /> |

</details>

## Features

### Students
- Wallet with top-ups, protected against double charges when the page is refreshed
- Course enrollment and a learning page with progress and an estimated finish date
- Tutor search by course, tutor profiles with ratings, and session booking
- Cancel upcoming bookings with an automatic refund
- Rate past sessions and raise disputes
- **Peer tutoring:** a student can also teach and switch to the tutor view without logging out

### Tutors
- Weekly availability with overlap detection
- Create sessions inside available hours, mark attendance and complete sessions
- Cancel a session and every booked student is refunded
- Earnings report with the platform commission, plus a rating breakdown
- Time-off requests and document uploads (PDF, JPG or PNG) for verification

### Staff
- **Support Agents** verify tutor documents, approve teaching requests and resolve disputes, with or without a refund
- **Team Leads** see a live platform dashboard, approve time off (sessions are reassigned), create staff accounts, suspend users and read revenue, workload and course reports
- **Admin** can open every staff page and add or remove any user; removing a user cleans up everything linked to them and refunds affected students

### Across the site
- Clear green and red feedback bars that say what changed or what to do instead
- A confirmation step that lists exactly what will happen before anything that can't be undone
- Profile pictures, cropped to a square and re-encoded so only real images are stored
- Private pages stay private after logging out, even with the Back button
- A safe error page that still works when the database is down
- Dark green theme with gentle animations that turn off when the system asks for reduced motion

## Tech stack

| Layer | Technology |
| --- | --- |
| Web | ASP.NET Web Forms, C#, .NET Framework 4.8 |
| Database | SQL Server (LocalDB), T-SQL stored procedures, views and functions |
| Data access | ADO.NET (`System.Data.SqlClient`) through a small `Db` helper |
| UI | Hand-written CSS, SVG logo, no front-end framework |

## Project structure

```
Mintor/
├── SETUP_DATABASE.sql          Builds the whole database in one run (safe to re-run)
├── sql/                        The same database split into readable parts
│   ├── 1_schema.sql            Tables and core procedures
│   ├── 2_procedures_and_views.sql
│   ├── 3_seed.sql              Demo users and data
│   └── 4_admin.sql             Admin account
├── TutoringPlatform.sln
└── TutoringPlatform/
    ├── Account/                Log in, register, my account
    ├── Student/                Student pages
    ├── Tutor/                  Tutor pages
    ├── Staff/                  Support Agent, Team Lead and Admin pages
    ├── Shared/                 Reusable controls and file handlers
    ├── Core/                   Base page, DB access, error mapping, menu
    └── Content/                CSS and logo
```

## Getting started

### Prerequisites
- **Visual Studio 2022 or newer** with the *ASP.NET and web development* workload
- The *.NET Framework 4.8 targeting pack* and *SQL Server Express LocalDB* components

### 1. Create the database

```powershell
sqllocaldb start MSSQLLocalDB
sqlcmd -S "(localdb)\MSSQLLocalDB" -E -i SETUP_DATABASE.sql
```

This creates the `MintorDB` database with demo data. You can also open `SETUP_DATABASE.sql` in VS Code with the SQL Server extension and run it there.

### 2. Run the site

Open `TutoringPlatform.sln` in Visual Studio and press **F5**.

> Using SQL Server Express instead of LocalDB? In `TutoringPlatform/Web.config`, change `Server=(localdb)\MSSQLLocalDB` to `Server=.\SQLEXPRESS`.

### Demo accounts

On the log in page, pick Student, Tutor or Staff first. Every demo password is `Test123`, except the admin.

| Role | Username | Notes |
| --- | --- | --- |
| Staff | `admin` | Password `Admin123`. Can do everything |
| Staff | `lead.laila` | Team Lead |
| Staff | `agent.karim` | Support Agent |
| Tutor | `tutor.omar` | Verified tutor with sessions, earnings and reviews |
| Tutor | `tutor.nour` | New tutor with documents waiting for review |
| Student | `student.sara` | Wallet balance, upcoming and past sessions, an open dispute |
| Student | `student.youssef` | Attended a past session |
| Student | `student.mona` | Peer tutor who can switch to the tutor view |

---

<sub>Built as part of a university team project.</sub>
