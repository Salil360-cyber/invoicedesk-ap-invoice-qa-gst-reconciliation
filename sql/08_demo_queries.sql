-- =====================================================================
-- InvoiceDesk: demo query pack (PostgreSQL)
-- Author: Salil Gokhale
-- Built with AI assistance. Every query was run on the InvoiceDesk
-- database and the results below were checked against the answer key.
--
-- HOW TO USE (pgAdmin 4, normal Query Tool):
--   1. Left side: right-click database "invoicedesk" -> Query Tool
--   2. Open this file (folder icon in the toolbar) or paste it
--   3. To run ONE query: select its text with the mouse and press F5
--   4. Result shows in the Data Output tab at the bottom
--
-- Run files 01 to 07 first (PSQL Tool), so the tables and views exist.
-- Tables : vendor_master, purchase_register, gstr_2b, payments, category_rates, exception_report
-- Views  : vendor_checks, invoice_checks, pr_flags, gst_2b_match, payment_match, payment_checks
-- =====================================================================


-- #####################################################################
-- Part 1: Data ko pehchano (5 tables)
-- #####################################################################

-- [1.1] Har table mein kitni rows
-- Load sahi hua ya nahi, sabse pehle yahi check karte hain.
SELECT 'vendor_master' AS tbl, COUNT(*) AS rows_count FROM vendor_master UNION ALL
SELECT 'purchase_register', COUNT(*) FROM purchase_register UNION ALL
SELECT 'gstr_2b', COUNT(*) FROM gstr_2b UNION ALL
SELECT 'payments', COUNT(*) FROM payments UNION ALL
SELECT 'category_rates', COUNT(*) FROM category_rates;
/* Result:
        tbl        | rows_count 
-------------------+------------
 vendor_master     |         99
 purchase_register |       2884
 gstr_2b           |       2835
 payments          |       2625
 category_rates    |         10
(5 rows)
*/

-- [1.2] Vendor master ki pehli 5 rows
-- Vendor = supplier. Har supplier ka ID, PAN, GSTIN, state aur payment terms.
SELECT vendor_id, vendor_name, pan, gstin, state_name, payment_terms_days, default_category
FROM vendor_master
ORDER BY vendor_id
LIMIT 5;
/* Result:
 vendor_id |         vendor_name         |    pan     |      gstin      |  state_name   | payment_terms_days |   default_category    
-----------+-----------------------------+------------+-----------------+---------------+--------------------+-----------------------
 V001      | Aditya Electricals Ltd      | KEGCW4131E | 27KEGCW4131E1Z0 | Maharashtra   |                 30 | Repairs & Maintenance
 V002      | Sigma Telecom Pvt Ltd       | ZSDCZ9387B |                 | Uttar Pradesh |                 15 | Telecom
 V003      | Konkan Electricals Pvt Ltd  | IUUCQ4536T | 07IUUCQ4536T1ZV | Delhi         |                 30 | Repairs & Maintenance
 V004      | Sterling Stationers Pvt Ltd | JUQCD8300K | 06JUQCD8300K1Z1 | Haryana       |                 30 | Office Supplies
 V005      | Nimbus Creatives LLP        | ONGFP5591K | 27ONGFP5591K1ZJ | Maharashtra   |                 45 | Marketing
(5 rows)
*/

-- [1.3] Purchase register ki pehli 5 rows
-- Purchase register = company ke books mein booked invoices.
SELECT pr_id, vendor_name, invoice_no, invoice_date, expense_category, taxable_value, gst_rate, total_amount
FROM purchase_register
ORDER BY pr_id
LIMIT 5;
/* Result:
  pr_id  |          vendor_name           |  invoice_no   | invoice_date |   expense_category    | taxable_value | gst_rate | total_amount 
---------+--------------------------------+---------------+--------------+-----------------------+---------------+----------+--------------
 PR00001 | Orbit Logistics Pvt Ltd        | OL/26-27/0002 | 2026-04-01   | Logistics             |      38162.85 |    12.00 |     42742.39
 PR00002 | Pinnacle Facility Services LLP | PF/26-27/0002 | 2026-04-01   | Repairs & Maintenance |      63670.07 |    18.00 |     75130.68
 PR00003 | Vardhan Broadband Ltd          | VB/26-27/0001 | 2026-04-01   | Telecom               |      47319.37 |    18.00 |     55836.86
 PR00004 | Trident & Associates           | T&/26-27/0001 | 2026-04-01   | Professional Fees     |     198824.05 |    18.00 |    234612.38
 PR00005 | Shree Travels LLP              | ST/26-27/0004 | 2026-04-01   | Travel                |      60179.08 |     5.00 |     64692.50
(5 rows)
*/

-- [1.4] Kul invoices aur kul value
-- README ka headline number: 2,884 invoices, lagbhag Rs 63 crore.
SELECT COUNT(*) AS invoices,
       ROUND(SUM(total_amount) / 10000000, 2) AS value_in_crore
FROM purchase_register;
/* Result:
 invoices | value_in_crore 
----------+----------------
     2884 |          63.03
(1 row)
*/

-- [1.5] Category-wise invoices aur value
-- GROUP BY ka basic example: category ke hisaab se count aur sum.
SELECT expense_category,
       COUNT(*) AS invoices,
       ROUND(SUM(total_amount), 2) AS total_value
FROM purchase_register
GROUP BY expense_category
ORDER BY total_value DESC;
/* Result:
   expense_category    | invoices | total_value  
-----------------------+----------+--------------
 Raw Materials         |     1197 | 510195243.00
 Logistics             |      496 |  41848910.24
 Marketing             |      112 |  16721157.80
 Repairs & Maintenance |      187 |  12569861.50
 Professional Fees     |       84 |  11934949.08
 Travel                |      301 |  11012265.47
 Cloud & Software      |       91 |   9477254.21
 Rent                  |       28 |   7452210.97
 Office Supplies       |      348 |   6988867.85
 Telecom               |       40 |   2061245.98
(10 rows)
*/


-- #####################################################################
-- Part 2: Vendor master checks (file 02)
-- #####################################################################

-- [2.1] Vendor checks ka count
-- View vendor_checks ke andar 4 checks hain. Expected 8 / 5 / 4 / 3.
SELECT check_name, COUNT(*) AS vendors
FROM vendor_checks
GROUP BY check_name
ORDER BY check_name;
/* Result:
    check_name    | vendors 
------------------+---------
 DUPLICATE_VENDOR |       8
 GSTIN_INVALID    |       5
 GSTIN_MISSING    |       4
 PAN_MISMATCH     |       3
(4 rows)
*/

-- [2.2] Jinka GSTIN missing hai (4 vendor)
-- View ko vendor_master se jodke naam bhi dikhaya.
SELECT c.vendor_id, v.vendor_name, v.pan, v.gstin
FROM vendor_checks c
JOIN vendor_master v USING (vendor_id)
WHERE c.check_name = 'GSTIN_MISSING'
ORDER BY c.vendor_id;
/* Result:
 vendor_id |        vendor_name        |    pan     | gstin 
-----------+---------------------------+------------+-------
 V002      | Sigma Telecom Pvt Ltd     | ZSDCZ9387B | 
 V054      | Neel Roadways Pvt Ltd     | BNLCD6328Z | 
 V055      | Maruti Castings Pvt Ltd   | KOZCZ2589Q | 
 V086      | Shree Infosystems Pvt Ltd | WCFCT9118N | 
(4 rows)
*/

-- [2.3] Jinka GSTIN ka format galat hai (5 vendor)
-- GSTIN 15 character ka hota hai, 14th character Z hota hai, shuru ke 2 digit state code (01 se 38). In paanchon mein length, state code ya Z galat hai.
SELECT c.vendor_id, v.vendor_name, c.detail AS wrong_gstin, LENGTH(c.detail) AS length
FROM vendor_checks c
JOIN vendor_master v USING (vendor_id)
WHERE c.check_name = 'GSTIN_INVALID'
ORDER BY c.vendor_id;
/* Result:
 vendor_id |           vendor_name           |   wrong_gstin    | length 
-----------+---------------------------------+------------------+--------
 V011      | Akash Steel Traders Ltd         | 24YPVCR0622U1Z   |     14
 V021      | Unity Facility Services Pvt Ltd | 00LOICX8080M1ZE  |     15
 V031      | Akash Logistics Pvt Ltd         | M7PSVCI5386Y1ZD  |     15
 V073      | Om Metals LLP                   | 27FMZFD6130Q1XQ  |     15
 V088      | Sigma & Associates              | 07RQEFK9552S1Z27 |     16
(5 rows)
*/

-- [2.4] Duplicate vendors (ek hi PAN, do naam)
-- Root cause yahi hai: ek supplier do baar bana hai alag naam se.
SELECT pan,
       STRING_AGG(vendor_id || ' ' || vendor_name, '  |  ' ORDER BY vendor_id) AS records
FROM vendor_master
GROUP BY pan
HAVING COUNT(*) > 1;
/* Result:
    pan     |                                        records                                        
------------+---------------------------------------------------------------------------------------
 HVKFG9531B | V010 Lotus Creatives LLP  |  V098 LOTUS CREATIVES LLP
 OVPFG4060D | V016 Trident & Associates  |  V099 TRIDENT & ASSOCIATES
 QQJCP1981R | V062 Swift Metals Pvt Ltd  |  V097 Swift Metals Private Limited
 WFFCY1291L | V024 Riddhi Freight Carriers Pvt Ltd  |  V096 Riddhi Freight Carriers Private Limited
(4 rows)
*/

-- [2.5] PAN mismatch (GSTIN ke andar ka PAN alag)
-- GSTIN ke 3rd se 12th character hi PAN hote hain. Wo PAN column se match hone chahiye.
SELECT vendor_id, detail
FROM vendor_checks
WHERE check_name = 'PAN_MISMATCH'
ORDER BY vendor_id;
/* Result:
 vendor_id |                   detail                    
-----------+---------------------------------------------
 V009      | GSTIN has JFBCF7492M, PAN column JFBCF7495M
 V014      | GSTIN has OSRCR2183D, PAN column OSRCR5183D
 V067      | GSTIN has LLVCZ9512J, PAN column LLVCZ9515J
(3 rows)
*/

-- [2.6] Bina view ke, scratch se: galat length wala GSTIN
-- Interviewer bole view mat use karo, toh seedha table pe likh do. Ye 5 mein se sirf 2 pakadta hai (length galat). Baaki 3 ka state code ya Z galat hai, wo view ke andar ke aur conditions pakadti hain.
SELECT vendor_id, vendor_name, gstin, LENGTH(gstin) AS length
FROM vendor_master
WHERE gstin IS NOT NULL
  AND LENGTH(gstin) <> 15;
/* Result:
 vendor_id |       vendor_name       |      gstin       | length 
-----------+-------------------------+------------------+--------
 V011      | Akash Steel Traders Ltd | 24YPVCR0622U1Z   |     14
 V088      | Sigma & Associates      | 07RQEFK9552S1Z27 |     16
(2 rows)
*/


-- #####################################################################
-- Part 3: Invoice checks (file 03)
-- #####################################################################

-- [3.1] Invoice checks ka count
-- Expected 20 / 24 / 20 / 15 / 10.
SELECT check_name, COUNT(*) AS invoices
FROM invoice_checks
GROUP BY check_name
ORDER BY check_name;
/* Result:
    check_name     | invoices 
-------------------+----------
 CATEGORY_MISMATCH |       20
 DUPLICATE_INVOICE |       24
 FIELD_MISSING     |       20
 TAX_AMOUNT_WRONG  |       15
 TAX_TYPE_WRONG    |       10
(5 rows)
*/

-- [3.2] Duplicate invoices ki list (pehli 10)
-- Same GSTIN + invoice number + total do baar book hua. Doosri booking duplicate hai.
SELECT f.pr_id, f.vendor_id, f.vendor_name, f.invoice_no, f.total_amount, f.booked_on
FROM pr_flags f
WHERE f.is_duplicate
ORDER BY f.total_amount DESC
LIMIT 10;
/* Result:
  pr_id  | vendor_id |               vendor_name               |  invoice_no   | total_amount | booked_on  
---------+-----------+-----------------------------------------+---------------+--------------+------------
 PR02882 | V074      | Shree Castings LLP                      | SC/26-27/0050 |    854821.94 | 2026-10-11
 PR02320 | V058      | Nova Castings Ltd                       | NC/26-27/0046 |    841181.93 | 2026-08-26
 PR01206 | V069      | Kaveri Polymers Pvt Ltd                 | KP/26-27/0017 |    488725.27 | 2026-06-17
 PR00824 | V097      | Swift Metals Private Limited            | SM/26-27/0017 |    314672.50 | 2026-05-23
 PR02406 | V067      | Neel Castings Pvt Ltd                   | NC/26-27/0043 |    290862.64 | 2026-09-02
 PR01271 | V092      | Vardhan Polymers Pvt Ltd                | VP/26-27/0030 |    195046.70 | 2026-06-21
 PR00875 | V098      | LOTUS CREATIVES LLP                     | LC/26-27/0006 |    165901.05 | 2026-05-26
 PR01914 | V042      | Shree Polymers Pvt Ltd                  | SP/26-27/0032 |    153516.36 | 2026-07-31
 PR01149 | V096      | Riddhi Freight Carriers Private Limited | RF/26-27/0012 |    153137.96 | 2026-06-14
 PR01939 | V099      | TRIDENT & ASSOCIATES                    | T&/26-27/0004 |    147437.63 | 2026-08-03
(10 rows)
*/

-- [3.3] Bina view ke, scratch se: duplicate groups
-- GROUP BY + HAVING COUNT(*) > 1. Ye 24 groups deta hai, har group mein 2 rows.
SELECT vendor_gstin, invoice_no, total_amount, COUNT(*) AS times_booked
FROM purchase_register
WHERE vendor_gstin IS NOT NULL AND invoice_no IS NOT NULL
GROUP BY vendor_gstin, invoice_no, total_amount
HAVING COUNT(*) > 1
ORDER BY total_amount DESC
LIMIT 10;
/* Result:
  vendor_gstin   |  invoice_no   | total_amount | times_booked 
-----------------+---------------+--------------+--------------
 27XOIFR0919X1ZS | SC/26-27/0050 |    854821.94 |            2
 06TBVCU3978P1ZG | NC/26-27/0046 |    841181.93 |            2
 09XKZCZ3809R1ZO | KP/26-27/0017 |    488725.27 |            2
 27QQJCP1981R1Z6 | SM/26-27/0017 |    314672.50 |            2
 27LLVCZ9512J1ZG | NC/26-27/0043 |    290862.64 |            2
 27OGSCD0300R1ZL | VP/26-27/0030 |    195046.70 |            2
 27HVKFG9531B1Z2 | LC/26-27/0006 |    165901.05 |            2
 27ANPCU4951A1ZG | SP/26-27/0032 |    153516.36 |            2
 27WFFCY1291L1ZZ | RF/26-27/0012 |    153137.96 |            2
 27OVPFG4060D1ZW | T&/26-27/0004 |    147437.63 |            2
(10 rows)
*/

-- [3.4] Galat tax amount (pehli 10)
-- Booked tax vs expected tax (taxable value x GST rate).
SELECT pr_id, vendor_name, invoice_no, detail
FROM invoice_checks
JOIN pr_flags USING (pr_id)
WHERE check_name = 'TAX_AMOUNT_WRONG'
ORDER BY pr_id
LIMIT 10;
/* Result:
  pr_id  |         vendor_name         |  invoice_no   |               detail                
---------+-----------------------------+---------------+-------------------------------------
 PR00005 | Shree Travels LLP           | ST/26-27/0004 | booked 4513.42, expected 3008.95
 PR00007 | Swift Metals Pvt Ltd        | SM/26-27/0008 | booked 58238.18, expected 52943.80
 PR00211 | Bharat Castings Pvt Ltd     | BC/26-27/0003 | booked 80473.00, expected 160946.00
 PR00313 | Riddhi Holidays Pvt Ltd     | RH/26-27/0002 | booked 1340.58, expected 893.72
 PR00480 | Shree Castings LLP          | SC/26-27/0007 | booked 44036.48, expected 88072.97
 PR00497 | Coral Ad Agency Pvt Ltd     | CA/26-27/0004 | booked 5953.09, expected 11906.17
 PR00734 | Vertex Freight Carriers Ltd | VF/26-27/0008 | booked 10354.30, expected 12942.88
 PR00750 | Meru Roadways Pvt Ltd       | MR/26-27/0012 | booked 12749.30, expected 8499.53
 PR01040 | Riddhi Holidays Pvt Ltd     | RH/26-27/0017 | booked 1973.56, expected 2466.96
 PR01156 | Orbit Logistics Pvt Ltd     | OL/26-27/0016 | booked 12193.10, expected 8128.73
(10 rows)
*/

-- [3.5] Tax type galat (IGST vs CGST+SGST)
-- Maharashtra (27) ke supplier pe CGST+SGST lagta hai, baaki states pe IGST.
SELECT c.pr_id, f.vendor_name, f.state_code, f.cgst, f.sgst, f.igst
FROM invoice_checks c
JOIN pr_flags f USING (pr_id)
WHERE c.check_name = 'TAX_TYPE_WRONG'
ORDER BY c.pr_id
LIMIT 10;
/* Result:
  pr_id  |            vendor_name             | state_code |   cgst   |   sgst   |   igst    
---------+------------------------------------+------------+----------+----------+-----------
 PR00510 | Sigma Travels Pvt Ltd              | 27         |     0.00 |     0.00 |    458.58
 PR00742 | Neel Castings Pvt Ltd              | 27         |     0.00 |     0.00 |  39003.28
 PR00779 | Sahas Castings Pvt Ltd             | 27         |     0.00 |     0.00 |  94736.65
 PR00828 | Deccan Freight Carriers Ltd        | 27         |     0.00 |     0.00 |  13702.10
 PR01303 | Orbit Tours Pvt Ltd                | 07         |  2142.24 |  2142.24 |      0.00
 PR01342 | Pinnacle Engineering Works Pvt Ltd | 24         |  6232.78 |  6232.78 |      0.00
 PR01380 | Aditya Polymers Pvt Ltd            | 27         |     0.00 |     0.00 | 142810.98
 PR01486 | Shree Castings LLP                 | 27         |     0.00 |     0.00 |  28187.58
 PR02373 | Kaveri Polymers Pvt Ltd            | 09         | 34101.54 | 34101.53 |      0.00
 PR02790 | Pragati Office Mart LLP            | 27         |     0.00 |     0.00 |    383.47
(10 rows)
*/

-- [3.6] Window function demo: ROW_NUMBER se duplicate pakadna
-- Ye wahi trick hai jo pr_flags view ke andar use hui hai. rn = 2 matlab doosri booking.
SELECT *
FROM (
  SELECT pr_id, vendor_gstin, invoice_no, total_amount, booked_on,
         ROW_NUMBER() OVER (PARTITION BY vendor_gstin, invoice_no, total_amount
                            ORDER BY booked_on, pr_id) AS rn
  FROM purchase_register
  WHERE vendor_gstin IS NOT NULL AND invoice_no IS NOT NULL
) t
WHERE rn > 1
ORDER BY total_amount DESC
LIMIT 5;
/* Result:
  pr_id  |  vendor_gstin   |  invoice_no   | total_amount | booked_on  | rn 
---------+-----------------+---------------+--------------+------------+----
 PR02882 | 27XOIFR0919X1ZS | SC/26-27/0050 |    854821.94 | 2026-10-11 |  2
 PR02320 | 06TBVCU3978P1ZG | NC/26-27/0046 |    841181.93 | 2026-08-26 |  2
 PR01206 | 09XKZCZ3809R1ZO | KP/26-27/0017 |    488725.27 | 2026-06-17 |  2
 PR00824 | 27QQJCP1981R1Z6 | SM/26-27/0017 |    314672.50 | 2026-05-23 |  2
 PR02406 | 27LLVCZ9512J1ZG | NC/26-27/0043 |    290862.64 | 2026-09-02 |  2
(5 rows)
*/


-- #####################################################################
-- Part 4: GST 2B matching (file 04)
-- #####################################################################

-- [4.1] 2B match ka status-wise count
-- Expected MATCHED 2760, MISSING_IN_2B 40, AMOUNT_MISMATCH 40, EXCLUDED_DUPLICATE 24, EXCLUDED_INCOMPLETE 20.
SELECT status, COUNT(*) AS invoices, ROUND(SUM(tax), 2) AS tax_in_books
FROM gst_2b_match
GROUP BY status
ORDER BY invoices DESC;
/* Result:
       status        | invoices | tax_in_books 
---------------------+----------+--------------
 MATCHED             |     2760 |  89961082.95
 AMOUNT_MISMATCH     |       40 |   1046463.06
 MISSING_IN_2B       |       40 |    957674.90
 EXCLUDED_DUPLICATE  |       24 |    647955.28
 EXCLUDED_INCOMPLETE |       20 |    502527.70
(5 rows)
*/

-- [4.2] GST credit at risk
-- Jin invoices ko supplier ne portal pe daala hi nahi, unka tax credit claim nahi ho sakta. Expected 957674.90.
SELECT SUM(tax) AS itc_at_risk
FROM gst_2b_match
WHERE status = 'MISSING_IN_2B';
/* Result:
 itc_at_risk 
-------------
   957674.90
(1 row)
*/

-- [4.3] Pehle kis supplier ke peeche padna hai (top 10)
-- Credit at risk supplier-wise. Business ko seedha action list milti hai.
SELECT v.vendor_name, COUNT(*) AS invoices, ROUND(SUM(m.tax), 2) AS tax_at_risk
FROM gst_2b_match m
JOIN vendor_master v USING (vendor_id)
WHERE m.status = 'MISSING_IN_2B'
GROUP BY v.vendor_name
ORDER BY tax_at_risk DESC
LIMIT 10;
/* Result:
       vendor_name       | invoices | tax_at_risk 
-------------------------+----------+-------------
 Kaveri Polymers Pvt Ltd |        2 |   253029.45
 Prakash Metals Pvt Ltd  |        3 |   174801.52
 Crest Polymers Ltd      |        2 |    77232.29
 Shree Polymers Pvt Ltd  |        1 |    52947.65
 Pawan Metals Pvt Ltd    |        2 |    52852.07
 Sterling Polymers Ltd   |        1 |    42803.17
 Sahas Metals Pvt Ltd    |        1 |    34300.27
 Bharat Castings Pvt Ltd |        1 |    27867.35
 Swift Metals Pvt Ltd    |        1 |    27728.30
 Ashoka Polymers LLP     |        1 |    25558.99
(10 rows)
*/

-- [4.4] Supplier ne daala par hamari books mein nahi (25)
-- NOT EXISTS: 2B mein hai, purchase register mein nahi.
SELECT b.b2b_id, b.supplier_name, b.invoice_no, b.total_tax
FROM gstr_2b b
WHERE NOT EXISTS (
  SELECT 1 FROM purchase_register p
  WHERE p.vendor_gstin = b.supplier_gstin AND p.invoice_no = b.invoice_no)
ORDER BY b.total_tax DESC
LIMIT 10;
/* Result:
 b2b_id |       supplier_name       |  invoice_no   | total_tax 
--------+---------------------------+---------------+-----------
 B00539 | Prakash Metals Pvt Ltd    | PM/26-27/0021 |  82608.21
 B00721 | Sterling Polymers Ltd     | SP/26-27/0015 |  44882.87
 B02714 | Nimbus Realty Pvt Ltd     | NR/26-27/9012 |  33591.76
 B00160 | Bharat Legal LLP          | BL/26-27/9007 |  24588.88
 B01929 | Aarav Steel Traders Ltd   | AS/26-27/0047 |  22065.57
 B00214 | Aditya Polymers Pvt Ltd   | AP/26-27/0005 |  18390.82
 B02200 | Nimbus Creatives LLP      | NC/26-27/9009 |  18167.47
 B02253 | Pinnacle Advisors Pvt Ltd | PA/26-27/9004 |  17436.69
 B00147 | Nimbus Infosystems Ltd    | NI/26-27/9003 |  15547.97
 B02270 | Nimbus Logistics Pvt Ltd  | NL/26-27/0027 |  13898.98
(10 rows)
*/

-- [4.5] Amount mismatch: books vs 2B side by side
-- Dono taraf ke taxable amount aur tax ek saath dekho.
SELECT pr_id, invoice_no, taxable_value AS books_taxable, b2b_taxable,
       tax AS books_tax, b2b_tax
FROM gst_2b_match
WHERE status = 'AMOUNT_MISMATCH'
ORDER BY ABS(tax - b2b_tax) DESC
LIMIT 10;
/* Result:
  pr_id  |  invoice_no   | books_taxable | b2b_taxable | books_tax |  b2b_tax  
---------+---------------+---------------+-------------+-----------+-----------
 PR00211 | BC/26-27/0003 |     894144.44 |   894144.44 |  80473.00 | 160946.00
 PR00480 | SC/26-27/0007 |     489294.27 |   489294.27 |  44036.48 |  88072.97
 PR02854 | AP/26-27/0057 |     429413.12 |   214706.56 |  77294.36 |  38647.18
 PR00623 | AC/26-27/0004 |     226817.29 |   113408.65 |  40827.11 |  20413.56
 PR02724 | SM/26-27/0049 |     189076.87 |    94538.43 |  34033.84 |  17016.92
 PR02679 | SM/26-27/0053 |     704904.79 |   634414.31 | 126882.86 | 114194.58
 PR02504 | AP/26-27/0057 |     119495.95 |    59747.97 |  21509.27 |  10754.63
 PR01259 | SL/26-27/0015 |     172492.81 |   172492.81 |  31048.70 |  20699.14
 PR01517 | PM/26-27/0034 |     439637.22 |   483600.94 |  79134.70 |  87048.17
 PR00720 | SM/26-27/0016 |     770267.51 |   731754.13 | 138648.15 | 131715.74
(10 rows)
*/


-- #####################################################################
-- Part 5: Payment checks (file 05)
-- #####################################################################

-- [5.1] Payment status-wise count aur value
-- Expected PAID_OK 2577, UNPAID_NOT_DUE 220, UNPAID_OVERDUE 20, UNDERPAID 18, OVERPAID 8, PAID_TWICE 6. CANNOT_CHECK ki value khaali dikhti hai kyunki us invoice ka total hi missing hai (NULL).
SELECT status, COUNT(*) AS invoices, ROUND(SUM(total_amount), 2) AS invoice_value
FROM payment_match
GROUP BY status
ORDER BY status;
/* Result:
       status       | invoices | invoice_value 
--------------------+----------+---------------
 CANNOT_CHECK       |        5 |              
 CANNOT_LINK        |        5 |     864750.47
 EXCLUDED_DUPLICATE |       24 |    4450851.47
 OVERPAID           |        8 |    2789724.66
 PAID_OK            |     2577 |  530129314.36
 PAID_TWICE         |        6 |    1007811.88
 UNDERPAID          |       18 |    3976557.11
 UNPAID_NOT_DUE     |      220 |   82234636.59
 UNPAID_NO_DATE     |        1 |     285458.43
 UNPAID_OVERDUE     |       20 |    4522861.13
(10 rows)
*/

-- [5.2] Do baar paid invoices (6)
-- Ek hi invoice ka paisa do baar gaya. Extra payment wapas lena hai.
SELECT pr_id, vendor_id, invoice_no, total_amount, n AS payments_made, paid
FROM payment_match
WHERE status = 'PAID_TWICE'
ORDER BY total_amount DESC;
/* Result:
  pr_id  | vendor_id |  invoice_no   | total_amount | payments_made |   paid    
---------+-----------+---------------+--------------+---------------+-----------
 PR00861 | V058      | NC/26-27/0013 |    311001.97 |             2 | 622003.94
 PR01461 | V075      | SI/26-27/0005 |    288239.59 |             2 | 576479.18
 PR02840 | V064      | TR/26-27/0030 |    184342.73 |             2 | 368685.46
 PR02156 | V028      | PM/26-27/0051 |    169033.14 |             2 | 338066.28
 PR01862 | V034      | PF/26-27/0011 |     33349.17 |             2 |  66698.34
 PR00805 | V083      | RH/26-27/0009 |     21845.28 |             2 |  43690.56
(6 rows)
*/

-- [5.3] Overdue aur unpaid (kitne din late)
-- Review date 31 Oct 2026 hai. Due date = invoice date + vendor ke payment terms.
SELECT pr_id, vendor_id, invoice_no, total_amount, due_date,
       DATE '2026-10-31' - due_date AS days_late
FROM payment_match
WHERE status = 'UNPAID_OVERDUE'
ORDER BY days_late DESC
LIMIT 10;
/* Result:
  pr_id  | vendor_id |  invoice_no   | total_amount |  due_date  | days_late 
---------+-----------+---------------+--------------+------------+-----------
 PR00064 | V082      | MR/26-27/0003 |    113265.76 | 2026-05-18 |       166
 PR00352 | V003      | KE/26-27/0001 |     64530.85 | 2026-05-19 |       165
 PR00144 | V080      | NL/26-27/0003 |     41588.21 | 2026-05-22 |       162
 PR00097 | V067      | NC/26-27/0011 |    314519.88 | 2026-06-05 |       148
 PR00251 | V059      | SM/26-27/0003 |    987454.85 | 2026-06-10 |       143
 PR00314 | V028      | PM/26-27/0001 |    424526.42 | 2026-06-16 |       137
 PR00297 | V059      | SM/26-27/0006 |    496583.48 | 2026-06-18 |       135
 PR00607 | V090      | PM/26-27/0005 |    274476.86 | 2026-06-22 |       131
 PR00478 | V017      | AP/26-27/0006 |    479543.78 | 2026-06-26 |       127
 PR00719 | V061      | VF/26-27/0012 |    166470.74 | 2026-06-29 |       124
(10 rows)
*/

-- [5.4] Payment checks ka count
-- Expected PAYMENT_NOT_LINKED 5, TDS_NOT_DEDUCTED 8.
SELECT check_name, COUNT(*) AS payments
FROM payment_checks
GROUP BY check_name
ORDER BY check_name;
/* Result:
     check_name     | payments 
--------------------+----------
 PAYMENT_NOT_LINKED |        5
 TDS_NOT_DEDUCTED   |        8
(2 rows)
*/

-- [5.5] TDS nahi kata (8 payments)
-- Professional fees aur rent pe 10 percent TDS kaatna zaroori hai.
SELECT c.payment_id, p.vendor_id, v.vendor_name, c.detail AS category, p.amount_paid, p.tds_deducted
FROM payment_checks c
JOIN payments p USING (payment_id)
JOIN vendor_master v USING (vendor_id)
WHERE c.check_name = 'TDS_NOT_DEDUCTED'
ORDER BY p.amount_paid DESC;
/* Result:
 payment_id | vendor_id |        vendor_name         |     category      | amount_paid | tds_deducted 
------------+-----------+----------------------------+-------------------+-------------+--------------
 PAY01047   | V076      | Lotus Consulting Ltd       | Professional Fees |   259244.37 |         0.00
 PAY01289   | V088      | Sigma & Associates         | Professional Fees |   225530.32 |         0.00
 PAY01298   | V038      | Pragati Properties Pvt Ltd | Rent              |   224007.15 |         0.00
 PAY00652   | V088      | Sigma & Associates         | Professional Fees |   127569.38 |         0.00
 PAY00034   | V038      | Pragati Properties Pvt Ltd | Rent              |    72998.86 |         0.00
 PAY00413   | V040      | Bharat Legal LLP           | Professional Fees |    54048.76 |         0.00
 PAY01566   | V040      | Bharat Legal LLP           | Professional Fees |    27412.56 |         0.00
 PAY02035   | V076      | Lotus Consulting Ltd       | Professional Fees |     9087.81 |         0.00
(8 rows)
*/


-- #####################################################################
-- Part 6: Final exception report (file 06)
-- #####################################################################

-- [6.1] Severity-wise total
-- Expected High 102, Medium 127, Low 50. Total 279.
SELECT severity, COUNT(*) AS exceptions
FROM exception_report
GROUP BY severity
ORDER BY CASE severity WHEN 'High' THEN 1 WHEN 'Medium' THEN 2 ELSE 3 END;
/* Result:
 severity | exceptions 
----------+------------
 High     |        102
 Medium   |        127
 Low      |         50
(3 rows)
*/

-- [6.2] Severity aur check-wise poori list (18 rows)
-- Saari 18 checks ek table mein.
SELECT severity, check_name, COUNT(*) AS exceptions
FROM exception_report
GROUP BY severity, check_name
ORDER BY CASE severity WHEN 'High' THEN 1 WHEN 'Medium' THEN 2 ELSE 3 END, exceptions DESC;
/* Result:
 severity |     check_name     | exceptions 
----------+--------------------+------------
 High     | MISSING_IN_2B      |         40
 High     | DUPLICATE_INVOICE  |         24
 High     | TAX_AMOUNT_WRONG   |         15
 High     | OVERPAID           |          8
 High     | PAID_TWICE         |          6
 High     | GSTIN_INVALID      |          5
 High     | GSTIN_MISSING      |          4
 Medium   | AMOUNT_MISMATCH    |         40
 Medium   | UNPAID_OVERDUE     |         20
 Medium   | FIELD_MISSING      |         20
 Medium   | UNDERPAID          |         18
 Medium   | TAX_TYPE_WRONG     |         10
 Medium   | TDS_NOT_DEDUCTED   |          8
... (output trimmed)
*/

-- [6.3] High severity rows: cause aur next action ke saath
-- Report ka asli kaam: sirf galti nahi, uska karan aur agla kadam bhi.
SELECT record_id, check_name, likely_cause, next_action
FROM exception_report
WHERE severity = 'High'
ORDER BY check_name, record_id
LIMIT 8;
/* Result:
 record_id |    check_name     |                           likely_cause                            |                 next_action                  
-----------+-------------------+-------------------------------------------------------------------+----------------------------------------------
 PR00739   | DUPLICATE_INVOICE | Same invoice booked again (often under a duplicate vendor record) | Reverse the second booking before it is paid
 PR00824   | DUPLICATE_INVOICE | Same invoice booked again (often under a duplicate vendor record) | Reverse the second booking before it is paid
 PR00875   | DUPLICATE_INVOICE | Same invoice booked again (often under a duplicate vendor record) | Reverse the second booking before it is paid
 PR01039   | DUPLICATE_INVOICE | Same invoice booked again (often under a duplicate vendor record) | Reverse the second booking before it is paid
 PR01049   | DUPLICATE_INVOICE | Same invoice booked again (often under a duplicate vendor record) | Reverse the second booking before it is paid
 PR01149   | DUPLICATE_INVOICE | Same invoice booked again (often under a duplicate vendor record) | Reverse the second booking before it is paid
 PR01206   | DUPLICATE_INVOICE | Same invoice booked again (often under a duplicate vendor record) | Reverse the second booking before it is paid
 PR01239   | DUPLICATE_INVOICE | Same invoice booked again (often under a duplicate vendor record) | Reverse the second booking before it is paid
(8 rows)
*/

-- [6.4] Kaun si table mein kitni galtiyan
-- Source ke hisaab se count.
SELECT source, COUNT(*) AS exceptions
FROM exception_report
GROUP BY source
ORDER BY exceptions DESC;
/* Result:
      source       | exceptions 
-------------------+------------
 purchase_register |        221
 gstr_2b           |         25
 vendor_master     |         20
 payments          |         13
(4 rows)
*/

-- [6.5] Clean invoices kitne (README mein 2,680, yaani 93 percent)
-- Jin invoices pe koi exception nahi.
SELECT COUNT(*) AS clean_invoices,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM purchase_register), 1) AS clean_percent
FROM purchase_register
WHERE pr_id NOT IN (SELECT record_id FROM exception_report WHERE source = 'purchase_register');
/* Result:
 clean_invoices | clean_percent 
----------------+---------------
           2680 |          92.9
(1 row)
*/


-- #####################################################################
-- Part 7: Interviewer kuch bhi puchhe, ready queries
-- #####################################################################

-- [7.1] Top 5 vendors (kul invoice value se)
-- JOIN + GROUP BY + ORDER BY + LIMIT.
SELECT vendor_id, vendor_name, COUNT(*) AS invoices, ROUND(SUM(total_amount), 2) AS total_value
FROM purchase_register
GROUP BY vendor_id, vendor_name
ORDER BY total_value DESC
LIMIT 5;
/* Result:
 vendor_id |       vendor_name       | invoices | total_value 
-----------+-------------------------+----------+-------------
 V079      | Prakash Metals Pvt Ltd  |       63 | 30339669.91
 V069      | Kaveri Polymers Pvt Ltd |       62 | 29746362.56
 V070      | Aarav Steel Traders Ltd |       63 | 28641844.26
 V074      | Shree Castings LLP      |       60 | 27744428.48
 V030      | Sterling Polymers Ltd   |       61 | 27157691.67
(5 rows)
*/

-- [7.2] Month-wise invoices aur value
-- DATE_TRUNC se mahine ke hisaab se group.
SELECT TO_CHAR(DATE_TRUNC('month', invoice_date), 'YYYY-MM') AS month,
       COUNT(*) AS invoices,
       ROUND(SUM(total_amount), 2) AS total_value
FROM purchase_register
WHERE invoice_date IS NOT NULL
GROUP BY 1
ORDER BY 1;
/* Result:
  month  | invoices | total_value  
---------+----------+--------------
 2026-04 |      490 | 104307790.13
 2026-05 |      491 | 112155295.90
 2026-06 |      483 | 101748608.96
 2026-07 |      470 | 103912093.86
 2026-08 |      471 | 102573397.74
 2026-09 |      474 | 104407788.03
(6 rows)
*/

-- [7.3] State-wise spend (CASE WHEN ke saath)
-- Maharashtra vs baaki states.
SELECT CASE WHEN v.state_code = '27' THEN 'Maharashtra' ELSE 'Other states' END AS supplier_state,
       COUNT(*) AS invoices,
       ROUND(SUM(p.total_amount), 2) AS total_value
FROM purchase_register p
JOIN vendor_master v USING (vendor_id)
GROUP BY 1
ORDER BY 3 DESC;
/* Result:
 supplier_state | invoices | total_value  
----------------+----------+--------------
 Maharashtra    |     2041 | 418300728.36
 Other states   |      843 | 211961237.74
(2 rows)
*/

-- [7.4] 5 lakh se bade invoices
-- Simple WHERE filter.
SELECT pr_id, vendor_name, invoice_no, total_amount
FROM purchase_register
WHERE total_amount > 500000
ORDER BY total_amount DESC
LIMIT 10;
/* Result:
  pr_id  |       vendor_name       |  invoice_no   | total_amount 
---------+-------------------------+---------------+--------------
 PR02345 | Ashoka Polymers LLP     | AP/26-27/0047 |   1060906.35
 PR02757 | Prakash Metals Pvt Ltd  | PM/26-27/0061 |   1060756.50
 PR00509 | Kaveri Polymers Pvt Ltd | KP/26-27/0016 |   1060552.25
 PR00963 | Aarav Steel Traders Ltd | AS/26-27/0015 |   1059634.97
 PR01813 | Aditya Polymers Pvt Ltd | AP/26-27/0038 |   1057713.13
 PR02617 | Aditya Polymers Pvt Ltd | AP/26-27/0059 |   1055261.07
 PR01285 | Prakash Metals Pvt Ltd  | PM/26-27/0023 |   1053884.31
 PR01822 | Sahas Metals Pvt Ltd    | SM/26-27/0031 |   1053486.25
 PR00765 | Prakash Metals Pvt Ltd  | PM/26-27/0018 |   1052081.65
 PR02810 | Ashoka Polymers LLP     | AP/26-27/0054 |   1049178.10
(10 rows)
*/

-- [7.5] Har vendor ka sabse bada invoice (window function)
-- RANK ka use. Har vendor mein rank 1 wali row. NULL total wali rows pehle hata di, warna wo upar aa jaati hain.
SELECT vendor_id, vendor_name, invoice_no, total_amount
FROM (
  SELECT vendor_id, vendor_name, invoice_no, total_amount,
         RANK() OVER (PARTITION BY vendor_id ORDER BY total_amount DESC) AS rnk
  FROM purchase_register
  WHERE total_amount IS NOT NULL
) t
WHERE rnk = 1
ORDER BY total_amount DESC
LIMIT 5;
/* Result:
 vendor_id |       vendor_name       |  invoice_no   | total_amount 
-----------+-------------------------+---------------+--------------
 V017      | Ashoka Polymers LLP     | AP/26-27/0047 |   1060906.35
 V079      | Prakash Metals Pvt Ltd  | PM/26-27/0061 |   1060756.50
 V069      | Kaveri Polymers Pvt Ltd | KP/26-27/0016 |   1060552.25
 V070      | Aarav Steel Traders Ltd | AS/26-27/0015 |   1059634.97
 V077      | Aditya Polymers Pvt Ltd | AP/26-27/0038 |   1057713.13
(5 rows)
*/

-- [7.6] Ek vendor ki poori kahani (V010 Lotus Creatives)
-- Duplicate vendor ka example: dono records ki invoices dekho.
SELECT vendor_id, vendor_name, COUNT(*) AS invoices, ROUND(SUM(total_amount), 2) AS total_value
FROM purchase_register
WHERE vendor_id IN ('V010', 'V098')
GROUP BY vendor_id, vendor_name
ORDER BY vendor_id;
/* Result:
 vendor_id |     vendor_name     | invoices | total_value 
-----------+---------------------+----------+-------------
 V010      | Lotus Creatives LLP |        9 |  1838943.27
 V098      | LOTUS CREATIVES LLP |        9 |  1223472.71
(2 rows)
*/
