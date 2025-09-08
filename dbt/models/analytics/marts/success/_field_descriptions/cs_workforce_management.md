# cs_workforce_management

{% docs cs_workforce_management__unique_key %}
Unique key of the model, granular to Reporting Date & CSM ID.
{% enddocs %}

{% docs cs_workforce_management__count_organizations %}
Number of organizations managed by the CSM at the Reporting Date.
{% enddocs %}

{% docs cs_workforce_management__count_organizations_excluding_scale %}
Number of organizations managed by the CSM at the Reporting Date, excluding clients in the Scale segment.
{% enddocs %}

{% docs cs_workforce_management__count_organizations_product_weight %}
Weighted sum of organizations adjusted considering the type of products contracted (considering the product with the highest weight per organization):
* PEO: 1.50
* GP: 1.50
* USP: 1.25
* EOR: 1.00
* IC: 0.50
* (Other): 0.25
{% enddocs %}

{% docs cs_workforce_management__count_organizations_product_weight_excluding_scale %}
Weighted sum of organizations adjusted considering the type of products contracted (considering the product with the highest weight per organization), excluding clients in the Scale segment:
* PEO: 1.50
* GP: 1.50
* USP: 1.25
* EOR: 1.00
* IC: 0.50
* (Other): 0.25
{% enddocs %}

{% docs cs_workforce_management__count_organizations_entl1 %}
Number of organizations in the 'ENT L1' CSM segment managed by the CSM at the Reporting Date.
{% enddocs %}

{% docs cs_workforce_management__count_organizations_entl2 %}
Number of organizations in the 'ENT L2' CSM segment managed by the CSM at the Reporting Date.
{% enddocs %}

{% docs cs_workforce_management__count_organizations_entl3 %}
Number of organizations in the 'ENT L3' CSM segment managed by the CSM at the Reporting Date.
{% enddocs %}

{% docs cs_workforce_management__count_organizations_mml1 %}
Number of organizations in the 'MM L1' CSM segment managed by the CSM at the Reporting Date.
{% enddocs %}

{% docs cs_workforce_management__count_organizations_mml2 %}
Number of organizations in the 'MM L2' CSM segment managed by the CSM at the Reporting Date.
{% enddocs %}

{% docs cs_workforce_management__count_organizations_mml3 %}
Number of organizations in the 'MM L3' CSM segment managed by the CSM at the Reporting Date.
{% enddocs %}

{% docs cs_workforce_management__count_organizations_smbl1 %}
Number of organizations in the 'SMB L1' CSM segment managed by the CSM at the Reporting Date.
{% enddocs %}

{% docs cs_workforce_management__count_organizations_smbl2 %}
Number of organizations in the 'SMB L2' CSM segment managed by the CSM at the Reporting Date.
{% enddocs %}

{% docs cs_workforce_management__count_organizations_smbl3 %}
Number of organizations in the 'SMB L3' CSM segment managed by the CSM at the Reporting Date.
{% enddocs %}

{% docs cs_workforce_management__count_organizations_entl1_excluding_scale %}
Number of organizations in the 'ENT L1' CSM segment managed by the CSM at the Reporting Date, excluding clients in the Scale segment.
{% enddocs %}

{% docs cs_workforce_management__count_organizations_entl2_excluding_scale %}
Number of organizations in the 'ENT L2' CSM segment managed by the CSM at the Reporting Date, excluding clients in the Scale segment.
{% enddocs %}

{% docs cs_workforce_management__count_organizations_entl3_excluding_scale %}
Number of organizations in the 'ENT L3' CSM segment managed by the CSM at the Reporting Date, excluding clients in the Scale segment.
{% enddocs %}

{% docs cs_workforce_management__count_organizations_mml1_excluding_scale %}
Number of organizations in the 'MM L1' CSM segment managed by the CSM at the Reporting Date, excluding clients in the Scale segment.
{% enddocs %}

{% docs cs_workforce_management__count_organizations_mml2_excluding_scale %}
Number of organizations in the 'MM L2' CSM segment managed by the CSM at the Reporting Date, excluding clients in the Scale segment.
{% enddocs %}

{% docs cs_workforce_management__count_organizations_mml3_excluding_scale %}
Number of organizations in the 'MM L3' CSM segment managed by the CSM at the Reporting Date, excluding clients in the Scale segment.
{% enddocs %}

{% docs cs_workforce_management__count_organizations_smbl1_excluding_scale %}
Number of organizations in the 'SMB L1' CSM segment managed by the CSM at the Reporting Date, excluding clients in the Scale segment.
{% enddocs %}

{% docs cs_workforce_management__count_organizations_smbl2_excluding_scale %}
Number of organizations in the 'SMB L2' CSM segment managed by the CSM at the Reporting Date, excluding clients in the Scale segment.
{% enddocs %}

{% docs cs_workforce_management__count_organizations_smbl3_excluding_scale %}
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

{% docs cs_workforce_management__max_logos_80perc %}
80% of the maximum number of organizations per CSM, taking into account their region and CSM segment.
{% enddocs %}

{% docs cs_workforce_management__segment_weight %}
Organization weight within a CSM's portfolio, based on their maximum number of organizations, taking into account their region and CSM segment (e.g. CSMs managing an 'ent l1' company in North America should have a maximum of 8 organizations therefore the segment weight is 1 / 8 = 0.125, meaning that each organization represents 12.5% of their portfolio).
{% enddocs %}

{% docs cs_workforce_management__segment_weight_80perc %}
Organization weight within a CSM's portfolio, based on 80% of their maximum number of organizations, taking into account their region and CSM segment (e.g. CSMs managing an 'ent l1' company in North America should have a maximum of 8 organizations therefore the segment weight is 1 / 6.4 = 0.156, meaning that each organization represents 15.6% of their portfolio).
{% enddocs %}

{% docs cs_workforce_management__ideal_book_size_usd %}
Ideal book size (ARR in USD) for a well-balanced workload based on the CSM's region and CSM segment.
{% enddocs %}

{% docs cs_workforce_management__entl1_weight %}
BoB weight of an organization in the 'ENT L1' segment - to be used for pivoting in Looker.
{% enddocs %}

{% docs cs_workforce_management__entl1_weight_80perc %}
BoB weight (80% capacity) of an organization in the 'ENT L1' segment - to be used for pivoting in Looker.
{% enddocs %}

{% docs cs_workforce_management__entl2_weight %}
BoB weight of an organization in the 'ENT L2' segment - to be used for pivoting in Looker.
{% enddocs %}

{% docs cs_workforce_management__entl2_weight_80perc %}
BoB weight (80% capacity) of an organization in the 'ENT L2' segment - to be used for pivoting in Looker.
{% enddocs %}

{% docs cs_workforce_management__entl3_weight %}
BoB weight of an organization in the 'ENT L3' segment - to be used for pivoting in Looker.
{% enddocs %}

{% docs cs_workforce_management__entl3_weight_80perc %}
BoB weight (80% capacity) of an organization in the 'ENT L3' segment - to be used for pivoting in Looker.
{% enddocs %}

{% docs cs_workforce_management__mml1_weight %}
BoB weight of an organization in the 'MM L1' segment - to be used for pivoting in Looker.
{% enddocs %}

{% docs cs_workforce_management__mml1_weight_80perc %}
BoB weight (80% capacity) of an organization in the 'MM L1' segment - to be used for pivoting in Looker.
{% enddocs %}

{% docs cs_workforce_management__mml2_weight %}
BoB weight of an organization in the 'MM L2' segment - to be used for pivoting in Looker.
{% enddocs %}

{% docs cs_workforce_management__mml2_weight_80perc %}
BoB weight (80% capacity) of an organization in the 'MM L2' segment - to be used for pivoting in Looker.
{% enddocs %}

{% docs cs_workforce_management__mml3_weight %}
BoB weight of an organization in the 'MM L3' segment - to be used for pivoting in Looker.
{% enddocs %}

{% docs cs_workforce_management__mml3_weight_80perc %}
BoB weight (80% capacity) of an organization in the 'MM L3' segment - to be used for pivoting in Looker.
{% enddocs %}

{% docs cs_workforce_management__smbl1_weight %}
BoB weight of an organization in the 'SMB L1' segment - to be used for pivoting in Looker.
{% enddocs %}

{% docs cs_workforce_management__smbl1_weight_80perc %}
BoB weight (80% capacity) of an organization in the 'SMB L1' segment - to be used for pivoting in Looker.
{% enddocs %}

{% docs cs_workforce_management__smbl2_weight %}
BoB weight of an organization in the 'SMB L2' segment - to be used for pivoting in Looker.
{% enddocs %}

{% docs cs_workforce_management__smbl2_weight_80perc %}
BoB weight (80% capacity) of an organization in the 'SMB L2' segment - to be used for pivoting in Looker.
{% enddocs %}

{% docs cs_workforce_management__smbl3_weight %}
BoB weight of an organization in the 'SMB L3' segment - to be used for pivoting in Looker.
{% enddocs %}

{% docs cs_workforce_management__smbl3_weight_80perc %}
BoB weight (80% capacity) of an organization in the 'SMB L3' segment - to be used for pivoting in Looker.
{% enddocs %}

{% docs cs_workforce_management__total_minutes_called %}
Sum of minutes spent in a gong call or meeting per day and csm.
{% enddocs %}

{% docs cs_workforce_management__total_calls %}
Total number of gong call or meeting per day and csm.
{% enddocs %}

{% docs cs_workforce_management__is_long_term_pto %}
Flag indicating whether or not the CSM is in long-term PTO (30 days or longer) as of the reporting date.
{% enddocs %}