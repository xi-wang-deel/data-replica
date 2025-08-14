# cs_workforce_management

{% docs cs_workforce_management__unique_key %}
Unique key of the model, granular to Reporting Date & CSM ID.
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
CSM Region, based on the most popular Account Owner Region among their organizations.
{% enddocs %}

{% docs cs_workforce_management__csm_sub_region_final %}
CSM Sub-Region, based on the most popular Account Owner Sub-Region among their organizations.
{% enddocs %}

{% docs cs_workforce_management__csm_manager_name %}
Name of the manager of the CSM.
{% enddocs %}

{% docs cs_workforce_management__csm_job_title_adjusted %}
The simplified job title of the CSM assigned to that Account in the reporting month.
{% enddocs %}

{% docs cs_workforce_management__csm_job_title_client_revenue_segment %}
CSM's client revenue segment, based on their job title:
* Associate CSM: L3
* CSM: L2
* Senior CSM: L1
{% enddocs %}

{% docs cs_workforce_management__csm_bob_client_ts_segment %}
CSM's client team-size segment, based on the most popular team-size among their book-of-business (ENT / MM / SMB).
{% enddocs %}

{% docs cs_workforce_management__csm_segment_final %}
CSM's client CSM segment, a combination of CSM BoB Client TS Segment and CSM Job Title Client Revenue Segment.
{% enddocs %}

{% docs cs_workforce_management__csm_segment_final_with_peo %}
Same as CSM Segment Final, but breaking out 'PEO' as a separate segment for clients with 10 or more PEO orgs in their BoB.
{% enddocs %}

{% docs cs_workforce_management__organization_count %}
Number of organizations managed by the CSM at the Reporting Date.
{% enddocs %}

{% docs cs_workforce_management__organization_count_excluding_scale %}
Number of organizations managed by the CSM at the Reporting Date, excluding clients in the Scale segment.
{% enddocs %}

{% docs cs_workforce_management__organization_count_product_weight %}
Organization count adjusted considering the type of products contracted (considering the product with the highest weight per organization):
* PEO: 1.50
* GP: 1.50
* USP: 1.25
* EOR: 1.00
* IC: 0.50
* (Other): 0.25
{% enddocs %}

{% docs cs_workforce_management__organization_count_product_weight_excluding_scale %}
Organization count adjusted considering the type of products contracted (considering the product with the highest weight per organization), excluding clients in the Scale segment:
* PEO: 1.50
* GP: 1.50
* USP: 1.25
* EOR: 1.00
* IC: 0.50
* (Other): 0.25
{% enddocs %}

{% docs cs_workforce_management__organization_count_entl1 %}
Number of organizations in the 'ENT L1' CSM segment managed by the CSM at the Reporting Date.
{% enddocs %}

{% docs cs_workforce_management__organization_count_entl2 %}
Number of organizations in the 'ENT L2' CSM segment managed by the CSM at the Reporting Date.
{% enddocs %}

{% docs cs_workforce_management__organization_count_entl3 %}
Number of organizations in the 'ENT L3' CSM segment managed by the CSM at the Reporting Date.
{% enddocs %}

{% docs cs_workforce_management__organization_count_mml1 %}
Number of organizations in the 'MM L1' CSM segment managed by the CSM at the Reporting Date.
{% enddocs %}

{% docs cs_workforce_management__organization_count_mml2 %}
Number of organizations in the 'MM L2' CSM segment managed by the CSM at the Reporting Date.
{% enddocs %}

{% docs cs_workforce_management__organization_count_mml3 %}
Number of organizations in the 'MM L3' CSM segment managed by the CSM at the Reporting Date.
{% enddocs %}

{% docs cs_workforce_management__organization_count_smbl1 %}
Number of organizations in the 'SMB L1' CSM segment managed by the CSM at the Reporting Date.
{% enddocs %}

{% docs cs_workforce_management__organization_count_smbl2 %}
Number of organizations in the 'SMB L2' CSM segment managed by the CSM at the Reporting Date.
{% enddocs %}

{% docs cs_workforce_management__organization_count_smbl3 %}
Number of organizations in the 'SMB L3' CSM segment managed by the CSM at the Reporting Date.
{% enddocs %}

{% docs cs_workforce_management__organization_count_entl1_excluding_scale %}
Number of organizations in the 'ENT L1' CSM segment managed by the CSM at the Reporting Date, excluding clients in the Scale segment.
{% enddocs %}

{% docs cs_workforce_management__organization_count_entl2_excluding_scale %}
Number of organizations in the 'ENT L2' CSM segment managed by the CSM at the Reporting Date, excluding clients in the Scale segment.
{% enddocs %}

{% docs cs_workforce_management__organization_count_entl3_excluding_scale %}
Number of organizations in the 'ENT L3' CSM segment managed by the CSM at the Reporting Date, excluding clients in the Scale segment.
{% enddocs %}

{% docs cs_workforce_management__organization_count_mml1_excluding_scale %}
Number of organizations in the 'MM L1' CSM segment managed by the CSM at the Reporting Date, excluding clients in the Scale segment.
{% enddocs %}

{% docs cs_workforce_management__organization_count_mml2_excluding_scale %}
Number of organizations in the 'MM L2' CSM segment managed by the CSM at the Reporting Date, excluding clients in the Scale segment.
{% enddocs %}

{% docs cs_workforce_management__organization_count_mml3_excluding_scale %}
Number of organizations in the 'MM L3' CSM segment managed by the CSM at the Reporting Date, excluding clients in the Scale segment.
{% enddocs %}

{% docs cs_workforce_management__organization_count_smbl1_excluding_scale %}
Number of organizations in the 'SMB L1' CSM segment managed by the CSM at the Reporting Date, excluding clients in the Scale segment.
{% enddocs %}

{% docs cs_workforce_management__organization_count_smbl2_excluding_scale %}
Number of organizations in the 'SMB L2' CSM segment managed by the CSM at the Reporting Date, excluding clients in the Scale segment.
{% enddocs %}

{% docs cs_workforce_management__organization_count_smbl3_excluding_scale %}
Number of organizations in the 'SMB L3' CSM segment managed by the CSM at the Reporting Date, excluding clients in the Scale segment.
{% enddocs %}

{% docs cs_workforce_management__csm_book_size_usd %}
ARR in USD of the organizations managed by the CSM in the last complete month.
{% enddocs %}

{% docs cs_workforce_management__csm_book_size_usd_excluding_scale %}
ARR in USD of the organizations managed by the CSM in the last complete month, excluding clients in the Scale segment.
{% enddocs %}

{% docs cs_workforce_management__max_logos %}
Maximum number of organizations per CSM, taking into account their region and CSM segment.
{% enddocs %}

{% docs cs_workforce_management__segment_weight %}
Organization weight within a CSM's portfolio, based on their maximum number organizations taking into account their region and CSM segment (e.g. CSMs managing an 'ent l1' company in North America should have a maximum of 8 organizations therefore the segment weight is 1 / 8 = 0.125, meaning that each organization represents 12.5% of their portfolio).
{% enddocs %}

{% docs cs_workforce_management__ideal_book_size_usd %}
Ideal book size (ARR in USD) for a well-balanced workload based on the CSM's region and CSM segment.
{% enddocs %}

{% docs cs_workforce_management__entl1_weight %}
BoB weight of an organization in the 'ENT L1' segment - to be used for pivoting in Looker.
{% enddocs %}

{% docs cs_workforce_management__entl2_weight %}
BoB weight of an organization in the 'ENT L2' segment - to be used for pivoting in Looker.
{% enddocs %}

{% docs cs_workforce_management__entl3_weight %}
BoB weight of an organization in the 'ENT L3' segment - to be used for pivoting in Looker.
{% enddocs %}

{% docs cs_workforce_management__mml1_weight %}
BoB weight of an organization in the 'MM L1' segment - to be used for pivoting in Looker.
{% enddocs %}

{% docs cs_workforce_management__mml2_weight %}
BoB weight of an organization in the 'MM L2' segment - to be used for pivoting in Looker.
{% enddocs %}

{% docs cs_workforce_management__mml3_weight %}
BoB weight of an organization in the 'MM L3' segment - to be used for pivoting in Looker.
{% enddocs %}

{% docs cs_workforce_management__smbl1_weight %}
BoB weight of an organization in the 'SMB L1' segment - to be used for pivoting in Looker.
{% enddocs %}

{% docs cs_workforce_management__smbl2_weight %}
BoB weight of an organization in the 'SMB L2' segment - to be used for pivoting in Looker.
{% enddocs %}

{% docs cs_workforce_management__smbl3_weight %}
BoB weight of an organization in the 'SMB L3' segment - to be used for pivoting in Looker.
{% enddocs %}

{% docs cs_workforce_management__is_csm_ramping_up %}
Flag indicating whether or not the CSM has started their employment within the previous 45 days.
{% enddocs %}

{% docs cs_workforce_management__is_peo_csm %}
Flag indicating whether or not the CSM is a PEO CSM (has 10 or more PEO organizations, or was appointed as such by CS Leadership).
{% enddocs %}

{% docs cs_workforce_management__is_last_available_reporting_date %}
Flag indicating whether or not the Reporting Date is the last available (to be used as a filter in dashboards).
{% enddocs %}

{% docs cs_workforce_management__is_csm_segment_overridden %}
Flag indicating whether or not the CSM's segment has been manually overriden.
{% enddocs %}

{% docs cs_workforce_management__reporting_date %}
Date for which the information is extracted.
{% enddocs %}

{% docs cs_workforce_management__total_minutes_called %}
Sum of minutes spent in a gong call or meeting per day and csm.
{% enddocs %}

{% docs cs_workforce_management__total_calls %}
Total number of gong call or meeting per day and csm.
{% enddocs %}