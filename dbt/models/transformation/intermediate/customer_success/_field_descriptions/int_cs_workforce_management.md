# int_cs_workforce_management

{% docs int_cs_workforce_management__unique_key %}
Unique key of the model, granular to Reporting Date & Organization ID.
{% enddocs %}

{% docs int_cs_workforce_management__client_csm_segment %}
CSM Segment of the organization on the Reporting Date, with Scale organizations defaulting to their CSMs' Segment Final.
{% enddocs %}

{% docs int_cs_workforce_management__most_demanding_product %}
Most demanding product contracted by the client as of the Reporting Date (PEO > GP > USP > EOR > IC > (Other)).
{% enddocs %}

{% docs int_cs_workforce_management__csm_job_title_client_revenue_segment %}
Revenue Segment of the CSM, based on their job title:
* Associate CSM: L3
* CSM: L2
* Senior CSM: L1
{% enddocs %}

{% docs int_cs_workforce_management__csm_bob_client_ts_segment %}
CSM's client team-size segment, based on the most popular team-size among their book-of-business (ENT / MM / SMB).
{% enddocs %}

{% docs int_cs_workforce_management__csm_bob_region %}
CSM "book-of-business" Region, based on the most popular Account Owner Region among their organizations.
{% enddocs %}

{% docs int_cs_workforce_management__csm_bob_sub_region %}
CSM "book-of-business" Sub-Region, based on the most popular Account Owner Sub-Region among their organizations.
{% enddocs %}

{% docs int_cs_workforce_management__csm_region_final %}
Final CSM Region, equal to the CSM's region in Salesforce (CSM Region).
{% enddocs %}

{% docs int_cs_workforce_management__csm_sub_region_final %}
Final CSM Sub-Region, equal to the CSM's sub-region in Salesforce (CSM Sub-Region).
{% enddocs %}

{% docs int_cs_workforce_management__csm_segment_final %}
CSM's client CSM segment, a combination of CSM BoB Client TS Segment and CSM Job Title Client Revenue Segment.
{% enddocs %}

{% docs int_cs_workforce_management__csm_segment_final_with_peo %}
Same as CSM Segment Final, but breaking out 'PEO' as a separate segment for clients with 10 or more PEO orgs in their BoB.
{% enddocs %}

{% docs int_cs_workforce_management__workload_weight %}
Multiplier to be applied to organization counts, taking into account the "most demanding" product per organization:
* PEO: 1.50
* GP: 1.50
* USP: 1.25
* EOR: 1.00
* IC: 0.50
* (Other): 0.25
{% enddocs %}

{% docs int_cs_workforce_management__is_scale %}
Flag indicating whether or not the client belongs to the Scale Pooled CSM Segment.
{% enddocs %}

{% docs int_cs_workforce_management__is_csm_ramping_up %}
Flag indicating whether or not the CSM has started their employment within the previous 45 days.
{% enddocs %}

{% docs int_cs_workforce_management__is_peo_csm %} 
Flag indicating whether or not the CSM is a PEO CSM (has 10 or more PEO organizations, or was appointed as such by CS Leadership). 
{% enddocs %}

{% docs int_cs_workforce_management__is_csm_segment_overridden %}
Flag indicating whether or not the CSM's segment has been manually overriden.
{% enddocs %}

{% docs int_cs_workforce_management__is_csm_team_lead %}
Flag indicating whether or not the CSM is acting as a team lead (and should therefore not be taken into account when estimating capacity).
{% enddocs %}

{% docs int_cs_workforce_management__is_last_available_reporting_date %}
Flag indicating whether or not the Reporting Date is the last available (to be used as a filter in dashboards).
{% enddocs %}

{% docs int_cs_workforce_management__is_last_available_reporting_date_of_month %}
Flag indicating whether or not or not the Reporting Date is the latest available in the model for that month - should correspond to the last day of the month for past months and to the day before for the current month.
{% enddocs %}

{% docs int_cs_workforce_management__reporting_date %}
Date for which the information is extracted.
{% enddocs %}

{% docs int_cs_workforce_management__last_complete_month %}
Last complete month as of the Reporting Date.
{% enddocs %}