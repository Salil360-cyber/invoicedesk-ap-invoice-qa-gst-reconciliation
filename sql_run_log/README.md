# SQL run log

I ran the InvoiceDesk SQL files 01 to 07 myself in PostgreSQL 18 (pgAdmin 4, PSQL Tool) on 22 Dec 2026 and compared every count with the answer key. Screenshots of each step are in [`screenshots/`](screenshots/).

| Step | File | What it does | Expected (answer key) | My run |
|---|---|---|---|---|
| 1 | `01_load.sql` | Creates 5 tables, loads the CSV files | 99 / 2,884 / 2,835 / 2,625 / 10 rows | Matched |
| 2 | `02_vendor_checks.sql` | Vendor master checks | Duplicate vendor 8, GSTIN invalid 5, GSTIN missing 4, PAN mismatch 3 | Matched |
| 3 | `03_invoice_checks.sql` | Purchase register checks | Category mismatch 20, duplicate invoice 24, field missing 20, tax amount wrong 15, tax type wrong 10 | Matched |
| 4 | `04_gst_2b_match.sql` | Purchase register vs GSTR-2B | ITC at risk 957,674.90; 25 rows in 2B but not in books | Matched |
| 5 | `05_payment_checks.sql` | Invoice vs payment, TDS | Paid OK 2,577; unpaid overdue 20; underpaid 18; overpaid 8; paid twice 6; not linked 5; TDS not deducted 8 | Matched |
| 6 | `06_exception_report.sql` | One exception report | 279 exceptions: High 102, Medium 127, Low 50 | Matched |
| 7 | `07_report_tables.sql` | Summary tables for the charts | COPY 18 / 5 / 10 / 31 / 7 | Matched |

After the run, `\dv` shows 6 views and `\dt` shows 6 tables ([screenshot](screenshots/list_of_views_and_tables.png)).

## Practice queries

[`sql/08_demo_queries.sql`](../sql/08_demo_queries.sql) has 38 queries with their results. The queries were prepared with AI assistance. I ran the six below in the pgAdmin Query Tool and checked each result against the expected value.

| Level | Question | Result |
|---|---|---|
| Easy | How many vendors are in Maharashtra? | 69 |
| Easy | How many invoices are in the Rent category? | 28 |
| Intermediate | Average invoice value by category, top 3 | Raw Materials 426,941.63; Rent 266,150.39; Marketing 149,296.05 |
| Intermediate | Invoices and total value by supplier state (JOIN), top 3 | Maharashtra 2,041 / 418,300,728.36; Delhi 215 / 66,723,562.95; Tamil Nadu 198 / 51,251,721.66 |
| Hard | Suppliers with more than Rs 50,000 GST credit at risk | 5 suppliers, Kaveri Polymers Pvt Ltd highest at 253,029.45 |
| Hard | Month-wise invoice count with a running total (window function) | 490, 981, 1,464, 1,934, 2,405, 2,879 |

Screenshots: [`screenshots/`](screenshots/) (files starting with `practice_`).

My notes on the SQL part: [`my_notes.md`](my_notes.md).
