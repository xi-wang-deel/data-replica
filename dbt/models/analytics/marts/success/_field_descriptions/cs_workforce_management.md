# cs_workforce_management

{% docs cs_workforce_management__unique_key %}
Unique key of the model, granular to Reporting Month & CSM ID.
{% enddocs %}

{% docs cs_workforce_management__csm_id %}
Salesforce identifier for the CSM.
{% enddocs %}

{% docs cs_workforce_management__csm_name %}
Name of the CSM.
{% enddocs %}

{% docs cs_workforce_management__csm_email %}
Email address of the CSM.
{% enddocs %}

{% docs cs_workforce_management__csm_region_final %}
CSM region, based on the most popular account owner region of their organizations (or their Salesforce region, as a fallback).
{% enddocs %}

{% docs cs_workforce_management__csm_sub_region_final %}
CSM sub-region, based on the most popular account owner sub-region of their organizations (or their Salesforce sub-region, as a fallback).
{% enddocs %}

{% docs cs_workforce_management__csm_manager_name %}
Name of the manager of the CSM.
{% enddocs %}

{% docs cs_workforce_management__csm_job_title %}
The job title of the CSM assigned to that Account in the reporting month.
{% enddocs %}

{% docs cs_workforce_management__csm_job_title_adjusted %}
The simplified job title of the CSM assigned to that Account in the reporting month.
{% enddocs %}

{% docs cs_workforce_management__csm_main_segment %}
CSM main segment, based on the most popular segment of their organizations.
{% enddocs %}

{% docs cs_workforce_management__csm_main_segment_adjusted %}
CSM main segment adjusted to contain only the level for organizations in North America (e.g. 'l1' instead of 'ent l1')
{% enddocs %}

{% docs cs_workforce_management__organization_count %}
Number of organizations managed by the CSM at the Reporting Month.
{% enddocs %}

{% docs cs_workforce_management__organization_count_excluding_outliers %}
Number of organizations managed by the CSM at the Reporting Month, excluding outliers (IQR method).
{% enddocs %}

{% docs cs_workforce_management__csm_product_factor %}
Organization count adjusted considering the type of products contracted (considering the product with the highest weight per organization):
* PEO: 1.50
* GP / USP: 1.25
* EOR: 1.00
* IC: 0.75
* SHD: 0.5
{% enddocs %}

{% docs cs_workforce_management__csm_book_size_usd %}
ARR in USD of the organizations managed by the CSM.
{% enddocs %}

{% docs cs_workforce_management__csm_book_size_usd_excluding_outliers %}
ARR in USD of the organizations managed by the CSM, excluding outliers (IQR method).
{% enddocs %}

{% docs cs_workforce_management__segment_weight %}
Organization weight within a CSM's portfolio, based on their maximum number organizations taking into account their segment (e.g. CSMs managing an 'ent l1' company in North America should have a maximum of 8 organizations therefore the segment weight is 1 / 8 = 0.125, meaning that each organization represents 12.5% of their portfolio).
{% enddocs %}

{% docs cs_workforce_management__ideal_book_size_usd %}
Ideal book size (ARR in USD) for a well-balanced workload based on the CSM's main segment.
{% enddocs %}

{% docs cs_workforce_management__pushing_book_size_usd %}
Pushing book size (ARR in USD) for a high-intensity workload based on the CSM's main segment.
{% enddocs %}

{% docs cs_workforce_management__extreme_book_size_usd %}
Extreme book size (ARR in USD) for an extreme-intensity workload based on the CSM's main segment.
{% enddocs %}

{% docs cs_workforce_management__reporting_month %}
Month for which the information is extracted.
{% enddocs %}
