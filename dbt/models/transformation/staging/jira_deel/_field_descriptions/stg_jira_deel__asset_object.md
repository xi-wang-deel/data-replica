# stg_jira_deel__asset_object

## IDs

{% docs stg_jira_deel__asset_object__asset_object_id %}
Unique identifier for the asset object. (VARCHAR)
{% enddocs %}

{% docs stg_jira_deel__asset_object__asset_object_workspace_id %}
Identifier for the workspace the asset object belongs to. (VARCHAR)
{% enddocs %}

{% docs stg_jira_deel__asset_object__asset_object_type_id %}
Identifier for the type/category of the asset object. (VARCHAR)
{% enddocs %}


## Strings

{% docs stg_jira_deel__asset_object__asset_object_key %}
Unique key string assigned to the asset object. (VARCHAR)
{% enddocs %}

{% docs stg_jira_deel__asset_object__asset_object_link %}
URL or hyperlink reference related to the asset object. (VARCHAR)
{% enddocs %}

{% docs stg_jira_deel__asset_object__asset_object_label %}
Label or short descriptor for the asset object. (VARCHAR)
{% enddocs %}

{% docs stg_jira_deel__asset_object__asset_object_name %}
Name of the asset object. (VARCHAR)
{% enddocs %}

{% docs stg_jira_deel__asset_object__asset_object_value %}
Composite value that uniquely identifies an asset object within its workspace.  
It is a string built by concatenating `asset_object_workspace_id` and `asset_object_id` using a colon (`:`) separator. (VARCHAR)
{% enddocs %}


## Numerics


## Booleans


## Dates


## Timestamps

{% docs stg_jira_deel__asset_object__created_at %}
Timestamp when the record was created (TIMESTAMP)
{% enddocs %}

{% docs stg_jira_deel__asset_object__updated_at %}
Timestamp when the record was last updated (TIMESTAMP)
{% enddocs %}

{% docs stg_jira_deel__asset_object__asset_object_event_ts %}
Event timestamp derived from the original `timestamps` field, converted from epoch milliseconds. (VARCHAR)
{% enddocs %}

{% docs stg_jira_deel__asset_object___fivetran_synced %}
Description for  Fivetran Synced (VARCHAR)
{% enddocs %}


## Semi-structured data


