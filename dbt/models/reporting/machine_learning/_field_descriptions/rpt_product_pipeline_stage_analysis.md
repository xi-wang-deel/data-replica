# rpt_product_pipeline_stage_analysis

{% docs rpt_product_pipeline_stage_analysis__primary_key %}
Surrogate key of Salesforce opportunity ID and Salesforce stage name
{% enddocs %}

{% docs rpt_product_pipeline_stage_analysis__stage_index %}
Integer index from stage_name_ordered
{% enddocs %}

{% docs rpt_product_pipeline_stage_analysis__is_reached_stage_date_interpolated %}
Whether or not reached_stage_date has been calculated from surrounding reached_stage_date
{% enddocs %}

{% docs rpt_product_pipeline_stage_analysis__reached_stage_date %}
Date of the first time a Salesforce opportunity was in a stage. Derived from daily snapshots
{% enddocs %}

{% docs rpt_product_pipeline_stage_analysis__days_to_next_stage %}
Days it took for opportunity to reach the next stage. NULL if reached_stage_date cannot be interpolated from surrounding reached_stage_date
{% enddocs %}

{% docs rpt_product_pipeline_stage_analysis__days_to_onboarding %}
Days it took for opportunity to reach onboarding. NULL if reached_stage_date cannot be interpolated from surrounding reached_stage_date
{% enddocs %}

{% docs rpt_product_pipeline_stage_analysis__days_to_closed_won %}
Days it took for opportunity to reach closed won. NULL if no daily snapshots of opportunity in closed won exists
{% enddocs %}

{% docs rpt_product_pipeline_stage_analysis__days_to_activation %}
Days it took for opportunity to reach activation. NULL if no daily snapshots of opportunity in activation exists
{% enddocs %}

{% docs rpt_product_pipeline_stage_analysis__days_to_go_live %}
Days it took for opportunity to reach go live. NULL if no daily snapshots of opportunity in go live exists
{% enddocs %}