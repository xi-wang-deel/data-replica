# stg_google_sheets_deel__revops_sales_targets

{% docs google_sheets_deel_revops_sales_targets__target_month %}
The month the target is for
{% enddocs %}

{% docs google_sheets_deel_revops_sales_targets__region %}
Region, matching the Salesforce Users table (eg. EMEA) 
{% enddocs %}

{% docs google_sheets_deel_revops_sales_targets__sub_region %}
Sub Region, matching the Salesforce Users table (eg. DACH) 
{% enddocs %}

{% docs google_sheets_deel_revops_sales_targets__tier %}
The tier the target is for, as a string
{% enddocs %}

{% docs google_sheets_deel_revops_sales_targets__segment %}
The segment the target is for (eg SMB)
{% enddocs %}

{% docs google_sheets_deel_revops_sales_targets__horsemen %}
The horsemen the target is for, as a string (eg Marketing)
{% enddocs %}

{% docs stg_google_sheets_deel__horseman_subregion_sqo_targets__segment %}
The company size segment the target is for, as a string (SMB, MM, ENT)
{% enddocs %}

{% docs google_sheets_deel_revops_sales_targets__metric %}
Metric that what target is for (eg SQO)
{% enddocs %}

{% docs google_sheets_deel_revops_sales_targets__target %}
The target for each metric
{% enddocs %}

# stg_google_sheets_deel__master_country_teams

{% docs google_sheets_deel_master_country_teams__row_id %}
google sheet row number
{% enddocs %}

{% docs google_sheets_deel_master_country_teams__country_code %}
2 letter country code
{% enddocs %}

{% docs google_sheets_deel_master_country_teams__mobility_specialists %}
Mobility specialists for that country
{% enddocs %}

{% docs google_sheets_deel_master_country_teams__mobility_regional_lead %}
Mobility regional team lead for that country
{% enddocs %}

{% docs google_sheets_deel_master_country_teams__visa_immigration_assessment %}
Owner for VIA by country
{% enddocs %}

{% docs google_sheets_deel_master_country_teams__hrx_regional_team_lead %}
contact email address of the hrx regional team lead
{% enddocs %}

{% docs google_sheets_deel_master_country_teams__fintech_backup %}
contact email address of the fintech backup
{% enddocs %}

{% docs google_sheets_deel_master_country_teams__legal_commercial %}
email address of the legal commercial contact
{% enddocs %}

{% docs google_sheets_deel_master_country_teams__treasury_owners %}
contact email address of the treasury owners
{% enddocs %}

{% docs google_sheets_deel_master_country_teams__payroll_team_lead %}
contact email address of the payroll team lead
{% enddocs %}

{% docs google_sheets_deel_master_country_teams__treasury_backup %}
contact email address of the treasury backup
{% enddocs %}

{% docs google_sheets_deel_master_country_teams__legal_employment_contractors %}
contact email address of the legal employment contractors
{% enddocs %}

{% docs google_sheets_deel_master_country_teams__support_country_specialist_back_up %}
contact email address of the support country specialist back_up
{% enddocs %}

{% docs google_sheets_deel_master_country_teams__mobility_invoicing %}
contact email address of the mobility invoicing
{% enddocs %}

{% docs google_sheets_deel_master_country_teams__mobility_specialists_backup %}
contact email address of the mobility specialists backup
{% enddocs %}

{% docs google_sheets_deel_master_country_teams__visa_immigration_assessment_back_up %}
contact email address of the visa immigration assessment back up
{% enddocs %}

{% docs google_sheets_deel_master_country_teams__payroll_regional_lead %}
contact email address of the payroll regional lead
{% enddocs %}

# stg_google_sheets_deel__revops_country_tier

{% docs google_sheets_deel__revops_country_tier__alpha_2 %}
2 letter country code
{% enddocs %}

{% docs google_sheets_deel__revops_country_tier__country_name %}
Country name, string literal
{% enddocs %}

{% docs google_sheets_deel__revops_country_tier__sales_tier %}
1 to 5 tier of countries by sales team
{% enddocs %}

{% docs google_sheets_deel__revops_country_tier__sales_subregion %}
Subregion of countries by sales team
{% enddocs %}

{% docs google_sheets_deel__revops_country_tier__sales_region %}
Region of countries by sales team
{% enddocs %}

{% docs google_sheets_deel__revops_country_tier__sales_team %}
Sales team of countries
{% enddocs %}

{% docs google_sheets_deel_jira_users__user_id %}
JIRA user unique identifier
{% enddocs %}

{% docs google_sheets_deel_jira_users__user_name %}
JIRA User display name
{% enddocs %}

{% docs google_sheets_deel_jira_users__user_status %}
JIRA User status in the tool 
{% enddocs %}

{% docs google_sheets_deel_jira_users__last_seen_in_jira_software_letsdeel %}
Last time user logged in JIRA
{% enddocs %}

{% docs google_sheets_deel_jira_users__email %}
JIRA User email
{% enddocs %}

{% docs google_sheets_deel_jira_users___fivetran_synced %}
Timestamp when row was synced in the Database
{% enddocs %}

# stg_google_sheets_deel__paid_channels_targets

{% docs google_sheets_deel_paid_channels_targets__target_month %}
The month the target is for
{% enddocs %}

{% docs google_sheets_deel_paid_channels_targets__region_tier %}
Region and tier, matching with Paid Mkt team's internal reporting 
{% enddocs %}

{% docs google_sheets_deel_paid_channels_targets__channel %}
Paid marketing channels, matching with Paid Mkt team's internal reporting 
{% enddocs %}

{% docs google_sheets_deel_paid_channels_targets__spend_budget %}
Monthly budget of region-tier and channel combos
{% enddocs %}

{% docs google_sheets_deel_paid_channels_targets__demo_occurred_target %}
The target for demo occurred metric
{% enddocs %}

{% docs google_sheets_deel_paid_channels_targets__download_target %}
The target for Download metric
{% enddocs %}

{% docs google_sheets_deel_paid_channels_targets__sqo_target %}
The target for sales qualified opportunity metric
{% enddocs %}

# stg_google_sheets_deel__paid_platforms_campaign_name_mapping

{% docs google_sheets_deel__paid_platforms_campaign_name_mapping__utm_medium %}
utm medium of paid platform
{% enddocs %}

{% docs google_sheets_deel__paid_platforms_campaign_name_mapping__utm_source %}
utm source of paid platform 
{% enddocs %}

{% docs google_sheets_deel__paid_platforms_campaign_name_mapping__listicle_name %}
listicle or any other identifier name that is specific to paid platform 
{% enddocs %}

{% docs google_sheets_deel__paid_platforms_campaign_name_mapping__campaign_name %}
utm campaign and campaign name of paid platform
{% enddocs %}




# stg_google_sheets_deel__big_dot_course_activity

{% docs stg_google_sheets_deel___big_dot_course__unique_course_id %}
Unique identifier for the BigDot course, representing a row in the source googlesheet
{% enddocs %}

{% docs stg_google_sheets_deel___big_dot_course__user_email_address %}
Email address for the Deel employee attending the course
{% enddocs %}

{% docs stg_google_sheets_deel___big_dot_course__user_segment %}
User's segment entered in BigDOT dataset
{% enddocs %}

{% docs stg_google_sheets_deel___big_dot_course__region %}
User's region entered in BigDOT dataset
{% enddocs %}

{% docs stg_google_sheets_deel___big_dot_course__direct_manager %}
Name of the user's manager
{% enddocs %}

{% docs stg_google_sheets_deel___big_dot_course__manager_email %}
Email of the user's manager
{% enddocs %}

{% docs stg_google_sheets_deel___big_dot_course__course_name %}
Name of BigDot course
{% enddocs %}

{% docs stg_google_sheets_deel___big_dot_course__course_enrollment_status %}
Status of the course, ex. completed, enrolled, suspended, in progress
{% enddocs %}

{% docs stg_google_sheets_deel___big_dot_course__keyword %}
Keyword from the BigDot course topic
{% enddocs %}

{% docs stg_google_sheets_deel___big_dot_course__product %}
Product Codes associated with the BigDOT course
{% enddocs %}

{% docs stg_google_sheets_deel___big_dot_course__final_score %}
Final score recorded for BigDot course
{% enddocs %}

{% docs stg_google_sheets_deel___big_dot_course__course_progress %}
Progress recorded for BigDot course, 0 - 100
{% enddocs %}

{% docs stg_google_sheets_deel___big_dot_course__training_material_time %}
Time spent on the BigDot course
{% enddocs %}

{% docs stg_google_sheets_deel___big_dot_course__is_course_required %}
True/ False: Is this course required for this user’s segment?
{% enddocs %}

{% docs stg_google_sheets_deel___big_dot_course__is_course_completed %}
True/ False: Does the course have a completion date present?
{% enddocs %}

{% docs stg_google_sheets_deel___big_dot_course__enrollment_date %}
Date that the user enrolled in the BigDot course
{% enddocs %}

{% docs stg_google_sheets_deel___big_dot_course__completion_date %}
Date that the user completed in the BigDot course
{% enddocs %}

{% docs stg_google_sheets_deel___big_dot_course__course_first_access_date %}
Date that the user first accessed the BigDot course
{% enddocs %}

{% docs stg_google_sheets_deel___big_dot_course__course_last_access_date %}
Date that the user last accessed the BigDot course
{% enddocs %}


# stg_google_sheets_deel__sales_attainment_quotas

{% docs stg_google_sheets_deel__sales_attainment_quotas__user_id %}
Salesforce User ID of the user the quota is for
{% enddocs %}

{% docs stg_google_sheets_deel__sales_attainment_quotas__email %}
Email of the user the quota is for
{% enddocs %}

{% docs stg_google_sheets_deel__sales_attainment_quotas__expansion_credited_rev %}
Expansion revenue credited to the user
{% enddocs %}

{% docs stg_google_sheets_deel__sales_attainment_quotas__expansion_quota %}
Expansion quote for the user
{% enddocs %}

{% docs stg_google_sheets_deel__sales_attainment_quotas__fully_ramped %}
True if the user was fully ramped for the month in question
{% enddocs %}

{% docs stg_google_sheets_deel__sales_attainment_quotas__manager %}
Manager of the user the quota is for
{% enddocs %}

{% docs stg_google_sheets_deel__sales_attainment_quotas__months_in_deel %}
Number of month the user has been in Deel
{% enddocs %}

{% docs stg_google_sheets_deel__sales_attainment_quotas__new_biz_credited_rev %}
New business revenue credited to the user
{% enddocs %}

{% docs stg_google_sheets_deel__sales_attainment_quotas__new_biz_quota %}
Quota for new business revenue for the user
{% enddocs %}

{% docs stg_google_sheets_deel__sales_attainment_quotas__on_leave %}
True if the user was on leave in the month in question
{% enddocs %}

{% docs stg_google_sheets_deel__sales_attainment_quotas__quota_month %}
Month that the quota was for
{% enddocs %}

{% docs stg_google_sheets_deel__sales_attainment_quotas__ramp_percentage %}
Percentage the user was ramped in the month in question
{% enddocs %}

{% docs stg_google_sheets_deel__sales_attainment_quotas__region %}
Region of the user the quota is for
{% enddocs %}

{% docs stg_google_sheets_deel__sales_attainment_quotas__role %}
Role of the user the quota is for
{% enddocs %}

{% docs stg_google_sheets_deel__sales_attainment_quotas__sales_team %}
Team of the user the quota is for
{% enddocs %}

{% docs stg_google_sheets_deel__sales_attainment_quotas__segment %}
Segment of the user the quota is for
{% enddocs %}

{% docs stg_google_sheets_deel__sales_attainment_quotas__subregion %}
Sub-region of the user the quota is for
{% enddocs %}

{% docs stg_google_sheets_deel__sales_attainment_quotas__total_quota %}
Total revenue quota for the user in question
{% enddocs %}

{% docs stg_google_sheets_deel__sales_attainment_quotas__total_revenue_credited %}
Total revenue credited to the user
{% enddocs %}

{% docs stg_google_sheets_deel__sales_attainment_quotas__user_name %}
Name of the user the quota is for
{% enddocs %}

{% docs stg_google_sheets_deel__sales_attainment_quotas__current_role_start_date %}
Date when the user started in their current role
{% enddocs %}

{% docs stg_google_sheets_deel__sales_attainment_quotas__start_date %}
Date when the user started in Deel
{% enddocs %}

{% docs stg_google_sheets_deel__sales_attainment_quotas__termination_date %}
The user's last day in Deel
{% enddocs %}

# stg_google_sheets_deel__mkt_country_tier

{% docs google_sheets_deel__mkt_country_tier__mkt_region_tier %}
Region tier of countries that are set by marketing team
{% enddocs %}

# stg_google_sheets_deel__zendesk_manual_mappings_channels

{% docs stg_google_sheets_deel_zendesk_manual_mappings_channels__via_channel %}
Dimension used to get the Zendesk original via_channel field  mapped in the gsheet to a Standardized channel name: https://docs.google.com/spreadsheets/d/1ZA56IbtdAiCIRFR6Ccp7Y_2FO7UyZFP0EKVqXlDp6gU/edit#gid=809018566
{% enddocs %}

{% docs stg_google_sheets_deel_zendesk_manual_mappings_channels__via_channel_category %}
Channel Category assigned to the channel in the gsheet manual mappings for each via_channel: https://docs.google.com/spreadsheets/d/1ZA56IbtdAiCIRFR6Ccp7Y_2FO7UyZFP0EKVqXlDp6gU/edit#gid=809018566
{% enddocs %}

{% docs stg_google_sheets_deel_zendesk_manual_mappings_channels__description %}
Description Category assigned to the channel in the gsheet manual mappings for each via_channel: https://docs.google.com/spreadsheets/d/1ZA56IbtdAiCIRFR6Ccp7Y_2FO7UyZFP0EKVqXlDp6gU/edit#gid=809018566
{% enddocs %}

{% docs stg_google_sheets_deel_zendesk_manual_mappings_channels__logic_channel %}
Logic used in the manual mapping to capture the channels that belong to each mapped row: https://docs.google.com/spreadsheets/d/1ZA56IbtdAiCIRFR6Ccp7Y_2FO7UyZFP0EKVqXlDp6gU/edit#gid=809018566
{% enddocs %}

{% docs stg_google_sheets_deel_zendesk_manual_mappings_channels__channel %}
Logic used in the manual mapping to capture the channels names that belong to each mapped row: https://docs.google.com/spreadsheets/d/1ZA56IbtdAiCIRFR6Ccp7Y_2FO7UyZFP0EKVqXlDp6gU/edit#gid=809018566
{% enddocs %}

{% docs stg_google_sheets_deel_zendesk_manual_mappings_channels__logic_tags %}
Logic used in the manual mapping to capture the tags that belong to each mapped row: https://docs.google.com/spreadsheets/d/1ZA56IbtdAiCIRFR6Ccp7Y_2FO7UyZFP0EKVqXlDp6gU/edit#gid=809018566
{% enddocs %}

{% docs stg_google_sheets_deel_zendesk_manual_mappings_channels__tags %}
Logic used in the manual mapping to capture the tags names that belong to each mapped row: https://docs.google.com/spreadsheets/d/1ZA56IbtdAiCIRFR6Ccp7Y_2FO7UyZFP0EKVqXlDp6gU/edit#gid=809018566
{% enddocs %}

{% docs stg_google_sheets_deel_zendesk_manual_mappings_channels__sql_key %}
SQL key used in the manual mapping for each row.
{% enddocs %}

# stg_google_sheets_deel__zendesk_manual_mappings__events

{% docs stg_google_sheets_deel_zendesk_manual_mappings_events__event_name %}
Event mapped in the gsheet to a set of tags, groups or specific requesters: https://docs.google.com/spreadsheets/d/1ZA56IbtdAiCIRFR6Ccp7Y_2FO7UyZFP0EKVqXlDp6gU/edit#gid=41009353
{% enddocs %}

{% docs stg_google_sheets_deel_zendesk_manual_mappings_events__event_category %}
Category assigned to the event in the gsheet manual mappings for each set of tags, groups or requesters: https://docs.google.com/spreadsheets/d/1ZA56IbtdAiCIRFR6Ccp7Y_2FO7UyZFP0EKVqXlDp6gU/edit#gid=41009353
{% enddocs %}

{% docs stg_google_sheets_deel_zendesk_manual_mappings_events__event_type %}
Type of event assigned to the event in the gsheet manual mappings for each set of tags, groups or requesters: https://docs.google.com/spreadsheets/d/1ZA56IbtdAiCIRFR6Ccp7Y_2FO7UyZFP0EKVqXlDp6gU/edit#gid=41009353
{% enddocs %}

{% docs stg_google_sheets_deel_zendesk_manual_mappings_events__owner %}
Owner of event assigned to the event in the gsheet manual mappings for each set of tags, groups or requesters: https://docs.google.com/spreadsheets/d/1ZA56IbtdAiCIRFR6Ccp7Y_2FO7UyZFP0EKVqXlDp6gU/edit#gid=41009353
{% enddocs %}

{% docs stg_google_sheets_deel_zendesk_manual_mappings_events__description %}
Description of event assigned to the event in the gsheet manual mappings for each set of tags, groups or requesters: https://docs.google.com/spreadsheets/d/1ZA56IbtdAiCIRFR6Ccp7Y_2FO7UyZFP0EKVqXlDp6gU/edit#gid=41009353
{% enddocs %}

{% docs stg_google_sheets_deel_zendesk_manual_mappings_events__logic_tags %}
Logic used in the manual mapping to capture the tags that belong to each mapped row: https://docs.google.com/spreadsheets/d/1ZA56IbtdAiCIRFR6Ccp7Y_2FO7UyZFP0EKVqXlDp6gU/edit#gid=41009353
{% enddocs %}

{% docs stg_google_sheets_deel_zendesk_manual_mappings_events__tags %}
Logic used in the manual mapping to capture the tags names that belong to each mapped row: https://docs.google.com/spreadsheets/d/1ZA56IbtdAiCIRFR6Ccp7Y_2FO7UyZFP0EKVqXlDp6gU/edit#gid=41009353
{% enddocs %}

{% docs stg_google_sheets_deel_zendesk_manual_mappings_events__logic_tags_2 %}
2nd Logic used in the manual mapping to capture the tags that belong to each mapped row: https://docs.google.com/spreadsheets/d/1ZA56IbtdAiCIRFR6Ccp7Y_2FO7UyZFP0EKVqXlDp6gU/edit#gid=41009353
{% enddocs %}

{% docs stg_google_sheets_deel_zendesk_manual_mappings_events__tags_2 %}
2nd Logic used in the manual mapping to capture the tags names that belong to each mapped row: https://docs.google.com/spreadsheets/d/1ZA56IbtdAiCIRFR6Ccp7Y_2FO7UyZFP0EKVqXlDp6gU/edit#gid=41009353
{% enddocs %}

{% docs stg_google_sheets_deel_zendesk_manual_mappings_events__logic_tags_3 %}
3rd Logic used in the manual mapping to capture the tags that belong to each mapped row: https://docs.google.com/spreadsheets/d/1ZA56IbtdAiCIRFR6Ccp7Y_2FO7UyZFP0EKVqXlDp6gU/edit#gid=41009353
{% enddocs %}

{% docs stg_google_sheets_deel_zendesk_manual_mappings_events__tags_3 %}
3rd Logic used in the manual mapping to capture the tags names that belong to each mapped row: https://docs.google.com/spreadsheets/d/1ZA56IbtdAiCIRFR6Ccp7Y_2FO7UyZFP0EKVqXlDp6gU/edit#gid=41009353
{% enddocs %}

{% docs stg_google_sheets_deel_zendesk_manual_mappings_events__logic_group_category %}
Logic used in the manual mapping to capture the groups that belong to each mapped row: https://docs.google.com/spreadsheets/d/1ZA56IbtdAiCIRFR6Ccp7Y_2FO7UyZFP0EKVqXlDp6gU/edit#gid=41009353
{% enddocs %}

{% docs stg_google_sheets_deel_zendesk_manual_mappings_events__group_category %}
Logic used in the manual mapping to capture the group names that belong to each mapped row: https://docs.google.com/spreadsheets/d/1ZA56IbtdAiCIRFR6Ccp7Y_2FO7UyZFP0EKVqXlDp6gU/edit#gid=41009353
{% enddocs %}

{% docs stg_google_sheets_deel_zendesk_manual_mappings_events__logic_requester %}
Logic used in the manual mapping to capture the requesters that belong to each mapped row: https://docs.google.com/spreadsheets/d/1ZA56IbtdAiCIRFR6Ccp7Y_2FO7UyZFP0EKVqXlDp6gU/edit#gid=41009353
{% enddocs %}

{% docs stg_google_sheets_deel_zendesk_manual_mappings_events__requester %}
Logic used in the manual mapping to capture the requester emails that belong to each mapped row: https://docs.google.com/spreadsheets/d/1ZA56IbtdAiCIRFR6Ccp7Y_2FO7UyZFP0EKVqXlDp6gU/edit#gid=41009353
{% enddocs %}

{% docs stg_google_sheets_deel_zendesk_manual_mappings_events__sql_logic %}
SQL Logic used in the manual mapping for each row.
{% enddocs %}

{% docs stg_google_sheets_deel_zendesk_manual_mappings_events__sql_key %}
SQL key used in the manual mapping for each row.
{% enddocs %}

# stg_google_sheets_deel__zendesk_manual_mappings__core_ops_programs

{% docs stg_google_sheets_deel_zendesk_manual_mappings_core_ops_programs__core_ops_program %}
Core Ops Program mapped in the gsheet to a set of root causes or specific conditions: https://docs.google.com/spreadsheets/d/1ZA56IbtdAiCIRFR6Ccp7Y_2FO7UyZFP0EKVqXlDp6gU/edit#gid=1936768050
{% enddocs %}

{% docs stg_google_sheets_deel_zendesk_manual_mappings_core_ops_programs__logic_root_cause_1 %}
Logic used in the manual mapping to capture the root causes that belong to each mapped row: https://docs.google.com/spreadsheets/d/1ZA56IbtdAiCIRFR6Ccp7Y_2FO7UyZFP0EKVqXlDp6gU/edit#gid=1936768050
{% enddocs %}

{% docs stg_google_sheets_deel_zendesk_manual_mappings_core_ops_programs__root_cause_1 %}
Logic used in the manual mapping to capture the root causes names that belong to each mapped row: https://docs.google.com/spreadsheets/d/1ZA56IbtdAiCIRFR6Ccp7Y_2FO7UyZFP0EKVqXlDp6gU/edit#gid=1936768050
{% enddocs %}

{% docs stg_google_sheets_deel_zendesk_manual_mappings_core_ops_programs__sql_key %}
SQL Logic used in the manual mapping for each row.
{% enddocs %}

# stg_google_sheets_deel__horseman_subregion_sqo_targets

{% docs stg_google_sheets_deel__horseman_subregion_sqo_targets__target_month %}
Calendar month of target
{% enddocs %}

{% docs stg_google_sheets_deel__horseman_subregion_sqo_targets__region %}
Region of target - that are defined by RevOps team - NAM, EMEA, LATAM or APAC
{% enddocs %}

{% docs stg_google_sheets_deel__horseman_subregion_sqo_targets__subregion %}
Subregion of target - that are defined by RevOps team - UKI, BENELUX, DACH, LATAM NON-BRAZIL etc.
{% enddocs %}

{% docs stg_google_sheets_deel__horseman_subregion_sqo_targets__horseman %}
Horseman of target - GROWTH-DIRECT, SDR-GROWTH-INFLUENCED, OUTBOUND-AE, OUTBOUND-SDR, PTNR-DIRECT, SDR-PTNR-INFLUENCED, INBOUND-PRODUCT
{% enddocs %}

{% docs stg_google_sheets_deel__horseman_subregion_sqo_targets__product %}
Product included in the sales qualified opportunity (note: each opportunity can be attributed to multiple products)
{% enddocs %}

{% docs stg_google_sheets_deel__horseman_subregion_sqo_targets__sqo_target %}
Sales Qualified Opportunity(SQO) target value
{% enddocs %}

{% docs stg_google_sheets_deel__horseman_subregion_sqo_targets__mrr_target %}
Expected MRR target value
{% enddocs %}

# stg_google_sheets_deel__jira_manual_mappings_customfields

{% docs stg_google_sheets_deel_jira_manual_mappings_customfields__customfield_id %}
Custom field Unique Identifier
{% enddocs %}

{% docs stg_google_sheets_deel_jira_manual_mappings_customfields__created_by %}
User who created the Custom field 
{% enddocs %}

{% docs stg_google_sheets_deel_jira_manual_mappings_customfields__customfield_status %}
Flags if the custom field is active or deleted
{% enddocs %}

{% docs stg_google_sheets_deel_jira_manual_mappings_customfields__field_type %}
Flags if the custom field accepts a single value or multiplevalues
{% enddocs %}

{% docs stg_google_sheets_deel_jira_manual_mappings_customfields__projects_using_field %}
Lists all the projects that are currently using this customfield
{% enddocs %}

{% docs stg_google_sheets_deel_jira_manual_mappings_customfields__is_available_in_snowflake %}
Flags if the custom field is available in Snowflake to be ingested downstream
{% enddocs %}

{% docs stg_google_sheets_deel_jira_manual_mappings_customfields__field_snowflake_name %}
Assigns the custom field a fiendly-user name in Snowflake
{% enddocs %}

{% docs stg_google_sheets_deel_jira_manual_mappings_customfields__snowflake_field_selection %}
Indicates what field type is used by the custom field, to map it and get the logic automatically in the macro
{% enddocs %}

{% docs stg_google_sheets_deel__map_primary_product__domain_product_name %}
The product name as written in the domain being mapped, e.g. the marketing campaign category string to map to a primary product
{% enddocs %}

{% docs stg_google_sheets_deel__map_primary_product__primary_product_code %}
The product code of the primary product, as written in Salesforce's Product 2 object (e.g. EOR)
{% enddocs %}

{% docs stg_google_sheets_deel__map_primary_product__business_unit %}
The business unit that the primary product in question belongs to
{% enddocs %}
