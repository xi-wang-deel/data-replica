{% docs cs_leaderboard__leaderboard_type %}
Type of leaderboard record, based on sub-department in salesforce. Either csm or obm value.
{% enddocs %}

{% docs cs_leaderboard__is_current_assignment %}
Returns TRUE where the assignee email value matches either the current CSM or OBM email. Using the SF_CSM_EMAIL and the sfdc.Onboarding_Manager_Account_Owner__r.Email field.
{% enddocs %}

{% docs cs_leaderboard__cs_leaderboard_id %}
Surrogate key representing a current assigned organization per CSM/OBM, or a task or note from Vitally.
{% enddocs %}





{% docs churn_and_retention__is_org_vitally_churn_noted %}
Returns True if the given organization has a vitally Churned Client note created in the given month.
{% enddocs %}

{% docs churn_and_retention__is_org_vitally_saas_drop_noted %}
Returns True if the given organization has a vitally Saas Revenue Drop note created in the given month.
{% enddocs %}




{% docs vitally_projects_api__project_org_country_key %}
Surrogate key created from a combination of organization_id and country_name. This field is utilized to join to the CSAT dataset that is connected to Vitally Projects for Global Payroll.
{% enddocs %}

{% docs vitally_projects_api__project_days_to_go_live %}
The number of days between the project's created_at value and the actual_go_live_date.
{% enddocs %}

{% docs vitally_projects_api__project_days_to_onboard %}
The number of days between the project's created_at value and the actual_completion_date.
{% enddocs %}

{% docs vitally_projects_api__project_months_since_pgl %}
The number of months since the planned_go_live data and the current date.
{% enddocs %}








{% docs gainsight_call_to_action__cta_reason %}
Value selected for the CTA reason
{% enddocs %}

{% docs gainsight_call_to_action__cta_type %}
Value selected for the CTA type
{% enddocs %}

{% docs gainsight_call_to_action__cta_priority %}
Value selected for the CTA priority
{% enddocs %}

{% docs gainsight_call_to_action__cta_status %}
Value selected for the CTA status
{% enddocs %}

{% docs gainsight_call_to_action__cta_gsid_url %}
Link to the CTA in Gainsight
{% enddocs %}

{% docs gainsight_task__task_type %}
Value selected for the Task type
{% enddocs %}

{% docs gainsight_task__task_priority %}
Value selected for the Task priority
{% enddocs %}

{% docs gainsight_task__task_status %}
Value selected for the Task status
{% enddocs %}

{% docs gainsight_success_plan__success_plan_type %}
Value selected for the Success Plan type
{% enddocs %}

{% docs gainsight_success_plan__success_plan_status %}
Value selected for the Success Plan status
{% enddocs %}

{% docs gainsight_success_plan__success_current_status %}
Current status of Success Plan i.e. the next non-complete CTA which is due for that success plan 
{% enddocs %}

# cs_onboarding

{% docs cs_onboarding__activated_contracts %}
Number of activated contracts within the success plan scope - by product.
{% enddocs %}

{% docs int_gainsight_success_plan_by_product__realized_mrr %}
Calculated field by product for the realized MRR. It is determined by multiplying the activated contracts by the sales price.
{% enddocs %}