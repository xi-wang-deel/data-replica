# stg_google_sheets_deel__zendesk_manual_mappings_events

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

{% docs stg_google_sheets_deel_zendesk_manual_mappings_events__is_surfaced_to_snowflake %}
TRUE if the tag event should be surfaced to Snowflake. This will be false in the cases where we've deprecated certain tag events.
{% enddocs %}

{% docs stg_google_sheets_deel_zendesk_manual_mappings_events__is_min_timestamp_calculated %}
TRUE if the tag event should have the min timestamp calculated. This is the timestamp when this tag was first added.
In most cases, this isn't necessary and therefore this will be false.
{% enddocs %}

{% docs stg_google_sheets_deel_zendesk_manual_mappings_events__is_max_timestamp_calculated %}
TRUE if the tag event should have the max timestamp calculated. This is the timestamp when this tag was last added.
In most cases, this isn't necessary and therefore this will be false.
{% enddocs %}

{% docs stg_google_sheets_deel_zendesk_manual_mappings_events__is_user_id_calculated %}
TRUE if the tag event should have the user_id of the person who first added the tag.
In most cases, this isn't necessary and therefore this will be false.
{% enddocs %}
