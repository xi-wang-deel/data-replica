# stg_dbt_machine_learning__contract_jobtitle_cleaned

{% docs stg_dbt_machine_learning__contract_jobtitle_cleaned__contract_id %}
Reference to public.contract table
{% enddocs %}

{% docs stg_dbt_machine_learning__contract_jobtitle_cleaned__is_job_title_extracted %}
True if job title is extracted from transformation.seeds.internal_jobtitles, False if not
{% enddocs %}

{% docs stg_dbt_machine_learning__contract_jobtitle_cleaned__is_seniority_level_extracted %}
True if seniority level is extracted from job title, False if not
{% enddocs %}

{% docs stg_dbt_machine_learning__contract_jobtitle_cleaned__is_seniority_level_reliable %}
False if no information about seniority level available and the value becomes "2" (mid seniority level), True otherwise.
{% enddocs %}

{% docs stg_dbt_machine_learning__contract_jobtitle_cleaned__job_title %}
Job title from int_employment_terms table. It is the input to generate the cleaned version
{% enddocs %}

{% docs stg_dbt_machine_learning__contract_jobtitle_cleaned__job_title_clean %}
Includes clean job title from the steps in salary insights pipeline. Null when job_title is null
{% enddocs %}

{% docs stg_dbt_machine_learning__contract_jobtitle_cleaned__job_title_clean_grouped %}
Includes grouped job title from the steps in salary insights pipeline. Null in many cases
{% enddocs %}

{% docs stg_dbt_machine_learning__contract_jobtitle_cleaned__seniority_level_clean %}
Includes the final seniority level to be used, which is either the one from dim_contracts table or the one extracted from job_title. 
In the cases where neither of this information is available, it is assumed to be "2" (mid seniority level)
{% enddocs %}

{% docs stg_dbt_machine_learning__contract_jobtitle_cleaned__unique_key %}
Unique key in int_employment_terms table needed for joining with it
{% enddocs %}

{% docs stg_dbt_machine_learning__contract_jobtitle_cleaned__saved_at %}
A timestamp of when this table was saved last
{% enddocs %}
