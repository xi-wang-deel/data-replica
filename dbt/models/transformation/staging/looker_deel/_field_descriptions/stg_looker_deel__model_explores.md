# stg_looker_deel__model_explores

{% docs stg_looker_deel__model_explores__explore_description %}
This field contains the description of the Looker explore. It provides an overview of the explore's purpose, the data it contains, and how it can be used for analysis. This description helps users understand the context and significance of the explore.
{% enddocs %}

{% docs stg_looker_deel__model_explores__explore_label %}
This field represents the user-friendly label of the Looker explore as it appears in the Looker UI. It is intended to be a concise, readable name that clearly communicates the explore's contents and purpose to end-users.
{% enddocs %}

{% docs stg_looker_deel__model_explores__explore_name %}
This field indicates the technical name of the Looker explore. It is used internally within Looker to reference the explore in LookML and other configurations. The name should follow consistent naming conventions to ensure clarity and ease of use.
{% enddocs %}

{% docs stg_looker_deel__model_explores__is_explore_hidden %}
This field specifies whether the explore is hidden from the Looker UI. If set to true, the explore will not be visible to end-users, which can be useful for internal testing or deprecated explores that should no longer be used.
{% enddocs %}

{% docs stg_looker_deel__model_explores__model_name %}
This field specifies the name of the Looker model to which the explore belongs. The model name helps in identifying the context and the set of explores, views, and dimensions that are associated with a particular subject area or data source.
{% enddocs %}

{% docs stg_looker_deel__model_explores__model_label %}
This field specifies the label of the Looker model to which the explore belongs. The model name helps in identifying the context and the set of explores, views, and dimensions that are associated with a particular subject area or data source.
{% enddocs %}

{% docs stg_looker_deel__model_explores___fivetran_synced %}
This field indicates whether the data for the explore has been synchronized with Fivetran. A true value signifies that the data is up-to-date with the source system via Fivetran's ETL processes, ensuring the accuracy and timeliness of the explore.
{% enddocs %}
