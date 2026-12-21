# IT Operations & SLA Intelligence Dashboard

## 1. Project Objective

Develop an interactive Tableau dashboard to analyze IT service desk operations, monitor SLA performance, compare support team efficiency, and identify ticket backlog issues.

## 2. Business Requirements

The dashboard should enable management to:

1. Monitor overall ticket volume and status.
2. Track resolved, open, and in-progress tickets.
3. Evaluate SLA compliance across support teams.
4. Identify SLA breaches by ticket priority.
5. Analyze pending-ticket backlog by age.
6. Monitor monthly ticket resolution trends.
7. Understand ticket distribution by issue category.

## 3. Functional Requirements

| ID | Requirement | Description |
| --- | --- | --- |
| FR01 | Total Tickets | Display the total number of unique tickets in the dataset. |
| FR02 | Ticket Status | Show ticket counts by status, including resolved, open, and in progress. |
| FR03 | SLA Monitoring | Display the number and percentage of tickets that met or breached SLA. |
| FR04 | Team Performance | Compare SLA compliance across support teams. |
| FR05 | Priority Analysis | Show SLA breach counts and rates by ticket priority. |
| FR06 | Backlog Analysis | Group unresolved tickets into the specified aging periods. |
| FR07 | Monthly Trend | Show the monthly number of tickets resolved over time. |
| FR08 | Category Analysis | Show ticket volume by issue category. |
| FR09 | Interactive Dashboard | Provide filters and interactive views that let users explore the data. |

## 4. Key Performance Indicators

- **Total Tickets:** Count of unique tickets recorded in the dataset.
- **Resolved Tickets:** Count of tickets with a resolved status.
- **Open Tickets:** Count of tickets with an open status.
- **In-Progress Tickets:** Count of tickets currently being worked on.
- **SLA Met:** Count of tickets that met the defined SLA target.
- **SLA Breached:** Count of tickets that exceeded the defined SLA target.
- **SLA Compliance Rate:** SLA-met tickets divided by tickets with an evaluable SLA result.

## 5. Analytical Requirements

### A. Monthly Ticket Resolution Trend

Show the number of tickets resolved each month, based on the ticket resolution date. Use a consistent date range and month definition.

### B. SLA Performance by Team

Compare SLA-met and SLA-breached tickets, and the SLA compliance rate, across the Hardware, Network, Service Desk, and Software teams.

### C. SLA Breach Rate by Priority

Show SLA breach counts and breach rates by ticket priority. Calculate the breach rate as breached tickets divided by tickets with an evaluable SLA result for that priority.

### D. Backlog Aging Analysis

Classify unresolved tickets by age using these periods:

- 0–2 days
- 3–5 days
- 6–10 days
- More than 10 days

Calculate age from the ticket creation date to the current date, or to a clearly defined reporting date. Include only unresolved tickets in backlog aging.

### E. Issue Category Distribution

Show the number of tickets in each issue category.

## 6. Technical Requirements

| Component | Technology |
| --- | --- |
| Database | MySQL |
| Data Preparation | SQL |
| Data Storage and Export | CSV |
| Visualization Platform | Tableau Public |
| Dashboard Development | Tableau worksheets and dashboards |

## 7. Dataset Requirements

The dataset should contain IT service desk ticket information and include:

- A unique ticket ID for each ticket.
- Ticket status.
- Ticket priority.
- Support team.
- Issue category.
- Ticket creation date.
- Ticket resolution date, where applicable.
- SLA target or an SLA met/breached indicator.
- Data needed to calculate ticket aging for unresolved tickets.

## 8. Expected Outcome

The completed dashboard should provide:

- A consolidated view of IT service desk operations.
- Clear visibility into ticket status and SLA performance.
- Identification of priorities with higher SLA breach rates.
- Comparisons of SLA performance across support teams.
- A clear view of the unresolved-ticket backlog by age.
- Insights that can support operational improvement.

## 9. Success Criteria

The project will be considered successful when:

- All required KPIs are displayed and match the dataset.
- Ticket status totals reconcile with the total ticket count, allowing for any documented additional statuses.
- SLA counts and rates use clearly defined calculations.
- All required visualizations are available.
- Dashboard labels, filters, and charts are clear and understandable.
- The published dashboard is accessible through Tableau Public.

## 10. Project Status

- **Status:** Completed
- **Dashboard Platform:** Tableau Public
- **Project Domain:** IT Operations and Service Desk Analytics
