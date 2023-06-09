{% docs invoice_report_description %}
This model is part of the invoice project that powers our Vitally traits, with a focus to align with the customer platform. You can read more about these models on the [Invoice Report](https://www.notion.so/deel/88e23b7bc86b49dd9f15e933d8895415) Notion page. 

### Receivable Status Logic

The logic for receivable status lives in base_invoices and fact_invoices. For ALL receivable statuses, we only consider where the following conditions are met:

* Invoice `contract_id` is greater than 0
* Invoice `amount` is greater than 0
* `contract_type` not in the types  (shield_msa, gp_client_agreement)

In addition to the above filters, below are the status specific conditions:

| Receivable Status | Criteria                                                                                                                                               |
|-------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------|
| Overdue           | • Invoice  status  is pending AND  shield_shielded_status  is pending • Current timestamp is greater than the invoice  due_date                        |
| Pending           | • Invoice  status  is pending AND  shield_shielded_status  is pending • Current timestamp is less than or equal to than the invoice  due_date OR NULL  |
| Processing        | • Invoice  status  is processing OR (invoice  status  is pending OR ( status  is pending AND shield_shielded_status is processing))                    |
|                   |                                                                                                                                                        |

### Invoice Report Base Model
The base invoice report table will return a record for each invoice and that a profile is eligible to pay. The goal of this base table is to define the logic for payment eligibility a single time, and aggregate the invoice records by profile and organization in the tables below.

Status Change Logic
    1. Overdue - we utilize the due date assigned to an invoice. For profile and org aggregations, we use the minimum due date across overdue invoices.
    2. Pending - we query for the first instance in which an invoice met the criteria for a pending invoice (refer to filters above).
    3. Processing - we utilize the paid_at date assigned to an invoice. For profile and org aggregations, we use the minimum paid_at date across processing invoices.

Note, this table will perform a filter around receivable status and profile role. 

* For overdue and pending invoices, this table will only show invoices where profile is role ADMIN or CONTROLLER.
* For overdue invoices, we remove any invoices that are types `EOR_DEPOSIT`, `GP_DEPOSIT_STATEMENT`, `SHIELD_DEPOSIT`.
* For processing invoices, we remove any invoices that DO NOT have a payment method including `bank_transfer`, `transferwise`, `coinbase`, `mercury_wire`.
* For processing invoices, we also filter our any invoices tied to parent invoices that DO NOT have a status of `processing`.
{% enddocs %}
