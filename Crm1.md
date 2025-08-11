# 📌 Financial CRM – Context & Build Specification

**Target Launch:** 25 Aug 2025 (IST)  
**Primary Stack:** Flutter (UI) + Firebase (Auth, Firestore, Storage, Functions) + Python (newsletter scraping)  
**Primary Users:** Financial Advisors & Admins

---

## 🎯 Objective
A **CRM** for financial advisors to:
- Manage clients via **table view** and **card-based profiles**
- Track **goals** and **investments** visually via timelines
- Automate reminders (birthdays, premium, SIP)
- Send newsletters & promotional updates
- Store all financial tools & results per client
- Maintain quick-access **NCA** & **EBU** updates

---

## 📂 CRM Overview

### **CRM Dashboard**
- **Views:**
  - **Table View** – sortable/filterable by Name, SIP, AUM, Area, etc.
  - **Card View** – sleek cards with high-level info & quick actions
- **Columns/Fields:**
  - Name, Age, Aadhaar, PAN, DOB, Area, Contact, Source, SIP, AUM, Insurance
- **Popup Notes:** Always-visible quick note section (rich text minimal)

---

## 👤 Client Profile – Tabs

1. **Profile Summary Tab**  
   Overview of basic info, SIP, AUM, insurance, and notes.

2. **Goal Timeline (Visual)**  
   - Vertical timeline showing goal additions & investment actions  
   - Auto-updated when a goal or touchpoint is added.

3. **Mapped Goals (Detailed)**  
   - Table/list of goals with: Type, Amount, Tenure, Fund Mapping, Progress %  
   - Types: Retirement, Education, Vacation, Car, House, Others.

4. **Touchpoints**  
   - Meeting date, type dropdown (Portfolio Review, etc.), description, next meeting date  
   - Linked to timeline automatically.

5. **Notes**  
   - Rich-text minimal notes field (auto-save).

6. **File Attachments**  
   - PDFs, images, etc. stored in Firebase Storage & linked to client.

7. **Tools Used**  
   - Shows all tools from **Tools Section** saved for this client:
     - Cash Surplus
     - Risk Appetite
     - HLV (and any others provided)
   - Each saved tool links to its details.

---

## 🧰 Tools Section

### Global Tools Repository
- **Purpose:** Central place to run calculations for any client or a new prospect.

**Available Tools (formats provided separately):**
- Cash Surplus  
- Risk Appetite  
- HLV  
- (Future: additional tools as needed)

**Workflow:**
- When running a tool for an existing client → results get saved to **client’s Tools tab**.
- When running for a new prospect → results are saved in **Tools repository** until a client profile is created.

---

## ⚙️ Automations

### 1. Birthday Reminders
- **Channels:** WhatsApp + Email
- **Trigger:** Daily 09:00 IST scan for birthdays in next 7 days.
- **Content:** Customizable message, optional image/video.

### 2. Newsletters
- **Frequency:** Weekly
- **Source:** Python scraping from SEBI, MoneyControl, ET, Mint.
- **Delivery:** Email (Mailgun/SendGrid).
- **Admin Controls:** Preview, Send Now, Client Opt-in.

### 3. Promotional Updates
- **Frequency:** Every 2 weeks
- **Format:** Images & Videos
- **Channels:** Email + WhatsApp Broadcast.

---

## 🔔 Notifications (Popups)
System-generated alerts:
- **NCA Updates** – When a new client is added (capture source & initial actions).
- **EBU Updates** – Existing business reminders & follow-up prompts.
- **Booked Future Touchpoints** – Meeting reminders.
- **Priority Items** – Any flagged item by admin.

---

## 🏠 Dashboard Top Priority Items
- **NCA Section:** At top of dashboard with latest acquisition leads.
- **EBU Section:** At top of dashboard with business updates.
- Format & fields to be shared separately.

---

## 🗂 Data Model (High-Level)

```
clients: { name, age, aadhaarMasked, panMasked, dob, area, contact, source, sip, aum, insurance, notes, advisorId }
timeline_events: { clientId, type, title, date, meta }
goals: { clientId, type, amount, tenure, fundMapping, progress, createdAt }
touchpoints: { clientId, date, type, description, nextDate, createdAt }
tools_used: { clientId, tool, inputs, outputs, fileRefs, createdAt }
automation_settings: { clientId, birthdayDate, premiumDueDates[], sipDay, emailOptIn, enabled }
notifications_log: { clientId, kind, status, attempts, runAt, error }
nca_logs: { clientId, source, notes, createdAt }
ebu_logs: { clientId, prompt, notes, createdAt }
newsletters: { issueDate, htmlUrl, subject, status }
```

---

## 🚦 Suggested Build Sequence
1. **CRM Table + Card View**
2. **Client Profile Tabs**
3. **Goals + Timeline**
4. **Touchpoints**
5. **Tools Section**
6. **Automations (Birthdays, SIP, Premium)**
7. **Newsletter**
8. **Promotional Updates**
9. **NCA + EBU Dashboard**
10. **Notifications**
11. **QA & Launch**

---

## 📅 Key Deadlines
- **Core CRM + Profile Tabs** → 14 Aug  
- **Goals + Timeline + Touchpoints** → 16 Aug  
- **Tools + Automations** → 21 Aug  
- **Newsletter + Promotions** → 22 Aug  
- **NCA + EBU + Notifications** → 24 Aug  
- **Launch** → 25 Aug
