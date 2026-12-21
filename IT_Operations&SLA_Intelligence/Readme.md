# IT Operations & SLA Intelligence Dashboard

## Project Overview

The **IT Operations & SLA Intelligence Dashboard** is an interactive Tableau dashboard designed to monitor IT service desk performance, analyze ticket resolution trends, track Service Level Agreement (SLA) compliance, and identify operational bottlenecks.

This project uses IT ticket management data to provide insights into ticket status, team performance, priority-wise SLA breaches, and backlog aging.

The main objective is to help IT managers and operations teams monitor service performance, improve efficiency, and make data-driven decisions.

## Business Problem

IT support teams handle many service requests and incidents. Without proper monitoring, it can be difficult to:

- Track overall ticket resolution performance.
- Monitor SLA compliance and identify SLA breaches.
- Compare performance across support teams.
- Identify high-priority tickets with SLA violations.
- Monitor pending tickets and aging backlogs.
- Understand monthly ticket resolution trends.

This dashboard addresses these challenges through interactive visualizations and KPI reporting.

## Tools and Technologies

| Tool | Purpose |
| --- | --- |
| Tableau Public | Data visualization and dashboard development |
| MySQL | Data storage, querying, preparation, and analysis |
| CSV | Dataset storage and data handling |

## Dataset Overview

The project uses an IT Operations ticket dataset containing **1,000 records**.

Key data dimensions include:

- Ticket ID
- Ticket status
- Priority
- Support team
- Issue category
- SLA status
- Backlog aging
- Created date
- Resolved date

## Dashboard Components

### Key Performance Indicators

1. Total tickets
2. Resolved tickets
3. Open tickets
4. In-progress tickets
5. SLA-met tickets
6. SLA-breached tickets

### Visualizations

1. Monthly ticket resolution trend
2. SLA performance by support team
3. SLA breach rate by priority
4. Backlog aging analysis
5. Issue category distribution

## Key Business Insights

- Out of 1,000 tickets, 700 were resolved, 150 remained open, and 150 were in progress.
- 600 tickets met SLA requirements, while 100 breached SLA.
- Hardware had the highest SLA compliance at 92%, followed by Network at 88%.
- Software had the lowest SLA compliance among the listed teams at 80.5%.
- Critical-priority tickets had the highest SLA breach rate at 20%.
- Backlog analysis helps identify tickets that remain unresolved for longer periods.

## Business Value

This dashboard helps organizations:

- Improve IT service desk efficiency.
- Monitor SLA compliance.
- Identify teams that may need performance improvements.
- Prioritize critical tickets.
- Reduce ticket backlog.
- Support operational decisions with data-driven insights.

## Project Deliverables

- SQL-based data preparation and analysis.
- Prepared dataset for Tableau.
- Interactive Tableau dashboard.
- Business insights and performance analysis.

## Dashboard Preview

[View the dashboard image](IT_Operations%26SLA_Intelligence/Images/IT_Operations_Dashboard.png)

## Tableau Public Dashboard

[Open the interactive Tableau dashboard](https://public.tableau.com/app/profile/sowmiya.s5928/viz/ITOperationsSLAIntelligence/SLADashboard)

## Conclusion

The IT Operations & SLA Intelligence Dashboard transforms IT ticket data into actionable business insights. It provides a consolidated view of service desk performance and helps stakeholders monitor operational efficiency, SLA compliance, and backlog management.

**Project Category:** Data Analytics, IT Operations, SLA Monitoring  
**Author:** Sowmiya Saravanan
