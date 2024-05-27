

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
