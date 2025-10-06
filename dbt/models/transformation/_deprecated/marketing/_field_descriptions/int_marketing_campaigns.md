# int_marketing_campaigns

{% docs int_marketing_campaigns_deprecated__unique_key %}
Surrogate key of source, medium and campaign, unique identifier for our advertising campaigns
{% enddocs %}

{% docs int_marketing_campaigns_deprecated__campaign_join_key %}
The field used to join different traffic sources to marketing_campaigns. This will match the entity sent as utm_campaign 
for each networks, either the name or ID of the campaign
{% enddocs %}

{% docs int_marketing_campaigns_deprecated__marketing_team %}
The team owning the budget for the campaign, e.g. "Paid"
{% enddocs %}

{% docs int_marketing_campaigns_deprecated__marketing_program %}
The program the marketing campaign belongs to, see https://docs.google.com/spreadsheets/d/1h0k6xhrMPNZnaJ1224e5o0F6zC1OnvtUlVo7Efidl3w/edit?gid=1488863523#gid=1488863523 
{% enddocs %}

{% docs int_marketing_campaigns_deprecated__campaign_id %}
The identifier of the campaign 
{% enddocs %}

{% docs int_marketing_campaigns_deprecated__campaign_name %}
The name fo the campaign
{% enddocs %}

{% docs int_marketing_campaigns_deprecated__funnel_stage %}
Lifecycle stage the campaign is targeting, e.g. "awareness", "conversion"
{% enddocs %}

{% docs int_marketing_campaigns_deprecated__utm_source %}
UTM Source sent for the campaign
{% enddocs %}

{% docs int_marketing_campaigns_deprecated__geo_info %}
The geo info extracted from campaign name, as generated in this sheet: https://docs.google.com/spreadsheets/d/1JxmowOfzPPuomD6ldRLcyvdmofDXNZFecf3R4SQxbBo/edit#gid=878956371.
It contains region, tier and country code info
{% enddocs %}

{% docs int_marketing_campaigns_deprecated__campaign_group %}
The campaign group info extracted from campaign name, as generated in this sheet: https://docs.google.com/spreadsheets/d/1JxmowOfzPPuomD6ldRLcyvdmofDXNZFecf3R4SQxbBo/edit#gid=878956371.
{% enddocs %}

{% docs int_marketing_campaigns_deprecated__campaign_type %}
The campaign type info extracted from campaign name, as generated in this sheet: https://docs.google.com/spreadsheets/d/1JxmowOfzPPuomD6ldRLcyvdmofDXNZFecf3R4SQxbBo/edit#gid=878956371.
{% enddocs %}

{% docs int_marketing_campaigns_deprecated__vendor %}
The vendor of campaign extracted from campaign name, as generated in this sheet: https://docs.google.com/spreadsheets/d/1JxmowOfzPPuomD6ldRLcyvdmofDXNZFecf3R4SQxbBo/edit#gid=878956371.
{% enddocs %}

{% docs int_marketing_campaigns_deprecated__ad_type %}
The ad type extracted from campaign name, as generated in this sheet: https://docs.google.com/spreadsheets/d/1JxmowOfzPPuomD6ldRLcyvdmofDXNZFecf3R4SQxbBo/edit#gid=878956371.
{% enddocs %}

{% docs int_marketing_campaigns_deprecated__campaign_details %}
The details of campaign extracted from campaign name, as generated in this sheet: https://docs.google.com/spreadsheets/d/1JxmowOfzPPuomD6ldRLcyvdmofDXNZFecf3R4SQxbBo/edit#gid=878956371.
It contains audience, targeting and other details of campaign
{% enddocs %}

{% docs int_marketing_campaigns_deprecated__campaign_category %}
The category of campaign extracted from campaign name, as generated in this sheet: https://docs.google.com/spreadsheets/d/1JxmowOfzPPuomD6ldRLcyvdmofDXNZFecf3R4SQxbBo/edit#gid=878956371.
{% enddocs %}

{% docs int_marketing_campaigns_deprecated__company_size %}
The company size targetted by campaign extracted from campaign name, as generated in this sheet: https://docs.google.com/spreadsheets/d/1JxmowOfzPPuomD6ldRLcyvdmofDXNZFecf3R4SQxbBo/edit#gid=878956371.
{% enddocs %}

{% docs int_marketing_campaigns_deprecated__is_searchbrand_type %}
The flag to identify whether the campaign is a search brand one
{% enddocs %}

{% docs int_marketing_campaigns_deprecated__is_abm_campaign %}
The flag to identify whether the campaign is an ABM one
{% enddocs %}

{% docs int_marketing_campaigns_deprecated__primary_product_code %}
Mapping of campaign category to deel primary product codes
{% enddocs %}

{% docs int_marketing_campaigns_deprecated__business_unit %}
Mapping of campaign category to deel business units
{% enddocs %}

{% docs int_marketing_campaigns_deprecated__segment %}
Grouping of campaign company size to deel company segment
{% enddocs %}

{% docs int_marketing_campaigns_deprecated__deel_region %}
Grouping of campaign region to deel region definitions. For instance: NAM + LATAM = AMS
{% enddocs %}

{% docs int_marketing_campaigns_deprecated__is_paid_program %}
Flag to identify whether the campaign is part of a paid program.
{% enddocs %}

{% docs int_marketing_campaigns_deprecated__is_evergreen_campaign %}
Flag to identify whether the campaign is an evergreen campaign.
{% enddocs %}

{% docs int_marketing_campaigns_deprecated__abm_campaign_program_type %}
Specifies the ABM program type associated with the campaign.
{% enddocs %}

{% docs int_marketing_campaigns_deprecated__paid_ads_okr_region_group %}
Defines the regional grouping for paid ads, aligning campaigns with regional OKRs.
{% enddocs %}

{% docs int_marketing_campaigns_deprecated__paid_ads_okr_channel_group %}
Defines the channel grouping for paid ads, aligning campaigns with channel-specific OKRs.
{% enddocs %}

{% docs int_marketing_campaigns_deprecated__campaign_region_tier %}
Specifies the regional tier of the campaign, categorizing regions into hierarchical levels e.g., AMS-T1, AMS-T3.
{% enddocs %}

{% docs int_marketing_campaigns_deprecated__marketing_program_source %}
Combination of marketing program and utm source fields.
{% enddocs %}