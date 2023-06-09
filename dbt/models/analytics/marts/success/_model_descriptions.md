{% docs pts_contracts %}
### Procedure

1. Query for the Account level data in the Vitally API. This includes the custom fields for:
    1. `pts_target_first_payment_date`
    2. `eors_first_pay_cycle`
    3. `ics_first_pay_cycle`
    4. `shield_first_pay_cycle`
    5. `hris_first_pay_cycle`
    6. The sum of the numeric fields above gives us `pts_target_active_contracts`
    7. NOTE: An account must have the `target_first_payment_date` set in salesforce to be considered for PTS metrics.
2. Query for all contracts that were active on the `pts_target_first_payment_date`, using the `fact_contract_history` model.
3. Query for all invoices, type PAYMENT, that were paid on **or** before the `pts_target_first_payment_date`.
4. Create a contract level table for all organizations with a valid target date value.
    1. This will display all contracts active on the `pts_target_first_payment_date` per organization.
    2. Create a boolean `is_pts_complete` — used to filter in Vitally. This will display TRUE if a contract was active on, and paid on/or before the pts_target_first_payment_date.

### Vitally Metrics

This model is utilized to send Vitally organization level metrics. Below is the query and definition for these metrics aggregations.

```sql
select
	organization_id,
    pts_target_first_payment_date,
    avg(pts_target_active_contracts) as pts_target_active_contracts,
    count(iff(is_pts_complete = true, contract_id, null)) as pts_target_active_contracts_complete_total,
    sum(iff(is_pts_complete = true and is_shielded = false and contract_type_group = 'eor', 1, 0)) as pts_target_active_contracts_complete_eor,
    sum(iff(is_pts_complete = true and is_shielded = true, 1, 0)) as pts_target_active_contracts_complete_shield,
    sum(iff(is_pts_complete = true and is_shielded = false and contract_type_group = 'payg', 1, 0)) as pts_target_active_contracts_complete_payg,
    sum(iff(is_pts_complete = true and is_shielded = false and contract_type_group = 'milestone', 1, 0)) as pts_target_active_contracts_complete_milestone,
    sum(iff(is_pts_complete = true and is_shielded = false and contract_type_group = 'fixed', 1, 0)) as pts_target_active_contracts_complete_fixed,
    sum(iff(is_pts_complete = true and is_shielded = false and contract_type_group not in ('fixed', 'milestone', 'payg', 'eor'), 1, 0)) as pts_target_active_contracts_complete_other
from transformation.dbt_success.int_pts_contracts
group by 1, 2
```

#### **Notes**

* For each metrics we are checking if `is_pts_complete` is true.
* For `pts_target_active_contracts_complete_shield`, we count all contracts where `is_shieled` is true.
{% enddocs %}







{% docs csat_typeform %}
### Context

The CSAT data is collected through typeform. We have three different surveys that we send to our customers, Scale Team, CSM, and OBM. Upstream on the *int_csat_typeform_surveys* model we set up logic to output a score for the entire survey.

* `Scale CSAT (+)` = Team Rating > 3 AND Platform Rating > 3
* `Scale CSAT (-)` = Team Rating ≤ 3 OR Platform Rating ≤ 3
* `CSM CSAT (+)` = CSM Rating > 3 AND Platform Rating > 3
* `CSM CSAT (-)` = CSM Rating ≤ 3 OR Platform Rating ≤ 3
* `OBM CSAT (+)` = OBM Rating > 3 AND Onboarding Rating > 3 AND Platform Rating > 3
* `OBM CSAT (-)` =  OBM Rating ≤ 3 OR Onboarding Rating ≤ 3 OR Platform Rating ≤ 3

For our analytics table for CSAT data, we join the base table containing a row per question/answer to our model outputting a score per survey. This table contains both answer and survey level dimensions in order to report analytics on both levels.
{% enddocs %}







{% docs cs_leaderboard %}
### Context

This model is designed to provide metrics captured at the account level, as well as the individual note and task level.

In this table, we output both records for leaderboard type CSM, OBM, or Support. For each leaderboard type, we provide a record per account assignment and any tasks or notes that the Deel employee is assigned. We utilize the `sub_department_c` field from salesforce users to filter each leaderboard for, ‘Onboarding’, ‘Support’, or ‘Customer Success’.

*Note that the same organization can appear twice on this model output. Once for the assignment to an OBM and another time for the CSM assignment — this is because we utilize different fields to map assignment per manager type. For this reason, you will need to filter by the `leaderboard_type` field to get records for either a CSM, an OBM, or a support team member.*

#### Notes

* OBM & Support
  * For the OBM & Support leaderboard records, we utilize the `sfdc.OBMManagerEmail_fx__c` field in Vitally tracking the current OBM assignment. Using a full outer join, we display all notes and tasks for this assignee.
* CSM
  * For the CSM records, we utilize the `SF_CSM` field to track the current CSM assignment. We perform the same full outer join using this field so that we can track assignment and task/note records. 
* What if historical tasks and notes don’t match the current assignee? 
  * For these instances, we have the full outer join which allows both records for the historical tasks and notes, as well as the current assignment record to be present.
* What if there is no current assignee? 
  * There can be a situation in which there is not a current assignment. This can occur naturally, or be the product of no `sub_department_c` value being present in Salesforce.
{% enddocs %}







{% docs churn_and_retention %}
### Context

We have introduced a new version of the churn model that now measures our changes in revenue data at the contract level. This lower granularity is key in deriving activity based metric at the organization level. Note that the revenue included in the churn model needs to be SaaS related and attributed at the contract level.

Using this new source will grant the ability to drill into an organization's activity to see what contracts are contributing to specific activity. For example, with this source you can see if a specific type of contract is causing a majority of churn at an organization. In addition, you could use fields like contract completed date to see if changes in revenue are caused by terminations or natural contract ends.

### Procedure

* Step 1 - Query revenue source
  * Query for revenue data per contract from revenue table. 
  * Filter for only SaaS streams. 
  * Group revenue data by month. 
* Step 2 - Transformations and labeling 
  * Use monthly revenue comparison to categorize **Contract Activity.**
  * Aggregate contract activity, and use monthly comparison to categorize **Organization Activity.**
* Step 3 - Join to related data sources 
  * Merge the churn data set to external sources for more data points. 
  * Join to contract metadata, vitally churn tracking, and contract termination details.
* Step 4 - Surface for Looker
  * Surface the analytics layer data mart to be queried in Snowflake and used for outbound analytics like Looker.

### Notes
See below for column descriptions around *activity_type* labels - we measure at both the contract and organization level. In the field descriptions below, we provide a table format describing each label.
{% enddocs %}
