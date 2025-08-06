# stg_jira_deel__asset_object

{% docs stg_jira_deel__asset_object_asset_object_id %}
Unique identifier for the asset object.
{% enddocs %}

{% docs stg_jira_deel__asset_object_asset_object_workspace_id %}
Identifier for the workspace the asset object belongs to.
{% enddocs %}

{% docs stg_jira_deel__asset_object_asset_object_type_id %}
Identifier for the type/category of the asset object.
{% enddocs %}

{% docs stg_jira_deel__asset_object_asset_object_key %}
Unique key string assigned to the asset object.
{% enddocs %}

{% docs stg_jira_deel__asset_object_asset_object_link %}
URL or hyperlink reference related to the asset object.
{% enddocs %}

{% docs stg_jira_deel__asset_object_asset_object_label %}
Label or short descriptor for the asset object.
{% enddocs %}

{% docs stg_jira_deel__asset_object_asset_object_name %}
Name of the asset object.
{% enddocs %}

{% docs stg_jira_deel__asset_object_asset_object_value %}
Composite value that uniquely identifies an asset object within its workspace.  
It is a string built by concatenating `asset_object_workspace_id` and `asset_object_id` using a colon (`:`) separator.
{% enddocs %}

{% docs stg_jira_deel__asset_object_created_at %}
Timestamp representing when the asset object was created.
{% enddocs %}

{% docs stg_jira_deel__asset_object_updated_at %}
Timestamp representing the last update to the asset object.
{% enddocs %}

{% docs stg_jira_deel__asset_object_asset_object_event_ts %}
Event timestamp derived from the original `timestamps` field, converted from epoch milliseconds.
{% enddocs %}

{% docs stg_jira_deel__asset_object__fivetran_synced %}
Timestamp indicating when the record was last synced by Fivetran.
{% enddocs %}

