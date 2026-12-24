# My notes on the SQL part

## In my own words

I used SQL on the financial data of a company: vendors, bills (invoices), GST and payments. I used it to find mistakes in the data.

1. I loaded 5 CSV files into 5 tables.
2. I checked the vendor list for mistakes, like GSTIN problems and the same supplier added two times.
3. I checked the bills for duplicate bills and tax mistakes.
4. I matched our bills with the government GSTR-2B data. This shows for which bills we get the GST tax credit and for which we may not.
5. I checked the payments: paid two times, paid too little or too much, paid late, and TDS not deducted.
6. I put all the problems in one report. I gave each problem a severity: High, Medium or Low.
7. I made small summary tables from the results.

In Excel, I also made a summary sheet and a bar chart. In the chart I used a filter to show only the top 10 suppliers.

Overall, I used SQL on financial data to find mistakes, and I matched GST data with payments to see what is wrong.

## What each SQL file does

*Prepared with AI assistance, reviewed by me.*

1. **01_load.sql:** This file creates 5 tables and loads the data from CSV files into them. All the other SQL files use these tables, so this file needs to be run first.
2. **02_vendor_checks.sql:** This file checks the vendor list. It finds vendors with missing GSTINs, wrong GSTINs, PAN details that do not match the GSTIN, and duplicate supplier records.
3. **03_invoice_checks.sql:** This file checks the invoices recorded in the system. It finds duplicate invoices, missing fields, wrong tax amounts, wrong tax types (CGST/SGST or IGST), and wrong expense categories.
4. **04_gst_2b_match.sql:** This file compares our invoices with the government GSTR-2B data. If a supplier has not reported an invoice, we may miss the tax credit. The file shows the amount at risk: 957,674.90.
5. **05_payment_checks.sql:** This file checks the payment status of each invoice. It finds duplicate payments, underpayments, overpayments, overdue unpaid invoices, and cases where TDS was not deducted.
6. **06_exception_report.sql:** This file puts all the issues from files 02 to 05 into one report. Each issue gets a severity level (High, Medium or Low). There are 279 issues in total.
7. **07_report_tables.sql:** This file creates small summary tables and exports them as CSV files. They were used to draw the charts.
