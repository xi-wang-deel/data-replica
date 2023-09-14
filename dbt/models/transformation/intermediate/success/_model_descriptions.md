{% docs int_vitally_churn_reasons %}
### Context

We store an incremental model outputting the vitally account records each day within the transformation layer of our database. With this we can track the churn reasons manually entered in Vitally when an organization churns.

We store a few critical values from the Vitally API, that we will explain further below around how they are utilized.

* `last_churn_month`
* `churned_reason`, `churned_sub_reason`, `churned_reason_addressable`

### Logic Defined

1. We isolate unique pairing of last_churn_month and churned reasons, sub reason, etc. For each pairing we grab the maximum date it was recorded.
2. With each pairing of churn month and reason, as well as the max date - we utilize the most recent input per last churn month value.
3. In utilizing this table, we join to the churn model to display values per org and ONLY where the organization has a matching churn month.

#### Example

*Note: this example is using dummy values in the table output.*

* Organization churns at end of January, and CSM is notified on February 1st…
  * Value for `last_churn_month` is January 
  * CSM enters a churn reason during February
  * **Both values, the last churn month and the reason are recorded together so we can use this pairing.**
* Organization churns at end of July, and CSM is notified on August 1st…
  * Value for `last_churn_month` is **updated** to July 
  * CSM enters a churn reason during August

Table Output

| organization_id | last_churn_month | churn reason |
|-----------------|------------------|--------------|
| 12345           | January          | aaa          |
| 12345           | July             | bbb          |
    
In this example, we can see the churn reason data with the associated month and organization, meaning we can join this to the churn data where we see an organization churns. 
{% enddocs %}


{% docs invoice_report_description %}
This model is part of the invoice project that powers our Vitally traits, with a focus to align with the customer platform. 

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
