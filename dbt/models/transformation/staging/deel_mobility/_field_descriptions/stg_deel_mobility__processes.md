# stg_deel_mobility__processes

{% docs stg_deel_mobility__processes__agent_id %}
ID of the agent assigned to the case
{% enddocs %}

{% docs stg_deel_mobility__processes__process_id %}
Unique ID for the record
{% enddocs %}

{% docs stg_deel_mobility__processes__created_at %}
Timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__processes__updated_at %}
Timestamp for record last updated time
{% enddocs %}

{% docs stg_deel_mobility__processes___fivetran_synced %}
""
{% enddocs %}

{% docs stg_deel_mobility__processes__csm_agent_id %}
Id of the CSM Agent supporting the process
{% enddocs %}

{% docs stg_deel_mobility__processes__gm_agent_id %}
Id of the GM Agent supporting the process
{% enddocs %}

{% docs stg_deel_mobility__processes__hrx_agent_id %}
Id of the HRX Agent supporting the process
{% enddocs %}

{% docs stg_deel_mobility__processes__last_process_status_update_id %}
Id of the last status update of the process
{% enddocs %}

{% docs stg_deel_mobility__processes__rejection_additional_details %}
Additional explanation as to why the process was rejected
{% enddocs %}

{% docs stg_deel_mobility__processes__rejection_reason %}
Reason for process rejection
{% enddocs %}

{% docs stg_deel_mobility__processes__expected_completion_date %}
Expected date for the completion of the process
{% enddocs %}



 # stg_deel_mobility__process_statuses

{% docs stg_deel_mobility__process_statuses__process_status_id %}
Unique ID for the record
{% enddocs %}

{% docs stg_deel_mobility__process_statuses__process_status_description %}
Description of the process status
{% enddocs %}

{% docs stg_deel_mobility__process_statuses__process_status_friendly_name %}
Friendly name of the process status
{% enddocs %}

{% docs stg_deel_mobility__process_statuses__process_status_kind %}
Process Status kind
{% enddocs %}

{% docs stg_deel_mobility__process_statuses__process_status_name %}
Name of the process status
{% enddocs %}

{% docs stg_deel_mobility__process_statuses__process_status_order %}
Order of the process status
{% enddocs %}

{% docs stg_deel_mobility__process_statuses__created_at %}
Timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__process_statuses__updated_at %}
Timestamp for record last updated time
{% enddocs %}

{% docs stg_deel_mobility__process_statuses___fivetran_synced %}
""
{% enddocs %}


 # stg_deel_mobility__process_status_updates

{% docs stg_deel_mobility__process_status_updates__author_id %}
Id of the agent who is performing the status update
{% enddocs %}

{% docs stg_deel_mobility__process_status_updates__created_by_id %}
Id of the agent who created the status update
{% enddocs %}

{% docs stg_deel_mobility__process_status_updates__note %}
Any notes the agent might have from the status change
{% enddocs %}

{% docs stg_deel_mobility__process_status_updates__process_status_update_id %}
Unique ID for the record
{% enddocs %}

{% docs stg_deel_mobility__process_status_updates__estimated_completion_date %}
Estimated date for the status completion
{% enddocs %}

{% docs stg_deel_mobility__process_status_updates__created_at %}
Timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__process_status_updates__updated_at %}
Timestamp for record last updated time
{% enddocs %}

{% docs stg_deel_mobility__process_status_updates___fivetran_synced %}
""
{% enddocs %}


 # stg_deel_mobility__document_files

{% docs stg_deel_mobility__document_files__file_id %}
Unique Id for the record
{% enddocs %}

{% docs stg_deel_mobility__document_files__s3_file_id %}
Unique ID for the file in the BE table
{% enddocs %}

{% docs stg_deel_mobility__document_files__created_at %}
Timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__document_files__updated_at %}
Timestamp for record last updated time
{% enddocs %}

{% docs stg_deel_mobility__document_files___fivetran_synced %}
""
{% enddocs %}


 # stg_deel_mobility__documents

{% docs stg_deel_mobility__documents__document_id %}
Unique ID for the record
{% enddocs %}

{% docs stg_deel_mobility__documents__immigration_document_requirement_id %}
""
{% enddocs %}

{% docs stg_deel_mobility__documents__owner_id %}
Id of the user who uploaded the document
{% enddocs %}

{% docs stg_deel_mobility__documents__is_in_immigration_wallet %}
Boolean for the Document being uploaded in the immigration wallet
{% enddocs %}

{% docs stg_deel_mobility__documents__created_at %}
timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__documents__updated_at %}
timestamp for record last updated
{% enddocs %}

{% docs stg_deel_mobility__documents___fivetran_synced %}
""
{% enddocs %}


 # stg_deel_mobility__document_types

{% docs stg_deel_mobility__document_types__document_type_id %}
Unique ID for the Record
{% enddocs %}

{% docs stg_deel_mobility__document_types__country %}
Country for which the document type is valid
{% enddocs %}

{% docs stg_deel_mobility__document_types__document_type_name %}
Name of the document type
{% enddocs %}

{% docs stg_deel_mobility__document_types__estimated_timeline %}
How long does the document type take to obtain
{% enddocs %}

{% docs stg_deel_mobility__document_types__fee %}
How much does obtaining the document type cost
{% enddocs %}

{% docs stg_deel_mobility__document_types__fee_currency %}
Currency in which the fee is charged
{% enddocs %}

{% docs stg_deel_mobility__document_types__is_available_to_sponsor %}
Boolean for can a company sponsor this document type
{% enddocs %}

{% docs stg_deel_mobility__document_types__requirements %}
Array with requirement data
{% enddocs %}

{% docs stg_deel_mobility__document_types__support_type %}
What contract types does this document type support
{% enddocs %}

{% docs stg_deel_mobility__document_types__validity %}
Timeline for the document type validity
{% enddocs %}

{% docs stg_deel_mobility__document_types__created_at %}
timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__document_types__updated_at %}
timestamp for record last update
{% enddocs %}

{% docs stg_deel_mobility__document_types___fivetran_synced %}
""
{% enddocs %}


 # stg_deel_mobility__immigration_wallet_versions

{% docs stg_deel_mobility__immigration_wallet_versions__immigration_wallet_id %}
""
{% enddocs %}

{% docs stg_deel_mobility__immigration_wallet_versions__immigration_wallet_version_id %}
Unique ID for the record
{% enddocs %}

{% docs stg_deel_mobility__immigration_wallet_versions__has_expiration %}
Does the document have a expiration date
{% enddocs %}

{% docs stg_deel_mobility__immigration_wallet_versions__created_at %}
timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__immigration_wallet_versions__expiry_date %}
date for record expiration date
{% enddocs %}

{% docs stg_deel_mobility__immigration_wallet_versions__updated_at %}
timestamp for record last update
{% enddocs %}

{% docs stg_deel_mobility__immigration_wallet_versions___fivetran_synced %}
""
{% enddocs %}