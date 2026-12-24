# Excel run log

I built the Excel version of InvoiceDesk myself on 23 and 24 Dec 2026, starting from the raw `excel/InvoiceDesk_Data.xlsx` and saving my work as [`excel/InvoiceDesk_My_Work.xlsx`](../excel/InvoiceDesk_My_Work.xlsx). The formulas were written with AI assistance. I typed each one in, filled the column down, and checked the count against the answer key before moving on. `InvoiceDesk_Solved.xlsx` is the reference answer.

Needs Excel 2021 or Microsoft 365 (XLOOKUP).

## Build log

| Block | Sheet | Columns I added | Expected (answer key) | My workbook |
|---|---|---|---|---|
| 1 | Vendor_Master | GSTIN_Missing, GSTIN_Invalid, PAN_Mismatch, Duplicate_Vendor | 4 / 5 / 3 / 8 | Matched |
| 2 | Purchase_Register | Tax_Booked, Duplicate, Missing_Field, Tax_Expected, Tax_Wrong | Duplicate 24, missing field 20, tax wrong 15 | Matched |
| 2 | Purchase_Register | Supplier_State, Tax_Type_Wrong, Vendor_Default_Category, Category_Mismatch | Tax type wrong 10, category mismatch 20 | Matched |
| 3 | Purchase_Register, GSTR_2B | Match_Key, GSTR2B_Taxable, GSTR2B_Tax, GST_2B_Status, In_Books | Matched 2,760; missing in 2B 40; amount mismatch 40; duplicate 24; incomplete 20; 25 rows in 2B not in books; GST credit at risk 957,674.90 | Matched |
| 4 | Purchase_Register, Payments | Pay_Key, Pay_Count, Paid_Plus_TDS, Due_Date, Payment_Status, Linked, TDS_Not_Deducted | Paid OK 2,577; not due 220; overdue 20; underpaid 18; overpaid 8; paid twice 6; not linked 5; TDS not deducted 8 | Matched |
| 5 | Summary | COUNTIF per check against the expected value | 18 checks, 279 in total | All OK |
| 6 | 3 PivotTables, 1 chart, conditional formatting | GST 2B status, payment status, suppliers with credit at risk | Same counts as above | Matched |

After the last block there are no formula errors in the workbook. I also recomputed the five invoice-level flags (duplicate, missing field, tax wrong, tax type wrong, category mismatch) separately in Python, and they agree with the workbook on all 2,884 rows.

## Screenshots

**Summary: 18 checks, 279 exceptions, every row OK**

![Summary sheet](screenshots/01_summary_279_all_ok.png)

**Vendor_Master with the four check columns (Yes is highlighted)**

![Vendor_Master](screenshots/02_vendor_master_checks.png)

**Purchase_Register with the invoice check columns**

![Purchase_Register](screenshots/03_purchase_register_checks.png)

**PivotTable 1: GSTR-2B match status (2,884 invoices)**

![Pivot GST 2B status](screenshots/04_pivot_gst_2b_status.png)

**PivotTable 2: payment status**

![Pivot payment status](screenshots/05_pivot_payment_status.png)

CANNOT_CHECK has no amount because the total amount is blank on those 5 invoices.

**PivotTable 3 and chart: suppliers with the most GST credit at risk (filter: MISSING_IN_2B, top 10)**

![Pivot suppliers at risk](screenshots/06_pivot_suppliers_at_risk_chart.png)

The total shown (7,69,121.06) covers the top 10 suppliers only. All 40 missing invoices together carry 9,57,674.90, as shown in PivotTable 1.
