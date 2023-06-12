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
