# stg_deel_payroll_data_sync_hub__history_log_records

{% docs stg_deel_payroll_data_sync_hub__history_log_records__contract_oid %}
Contract OID as per the public.contract table
{% enddocs %}

{% docs stg_deel_payroll_data_sync_hub__history_log_records__history_log_record_id %}
Table PK
{% enddocs %}

{% docs stg_deel_payroll_data_sync_hub__history_log_records__legal_entity_id %}
ID of the Legal Entity associated with the record as per the public.LegalEntities table
{% enddocs %}

{% docs stg_deel_payroll_data_sync_hub__history_log_records__triggered_by_profile_id %}
Profile ID of the user that triggered the manual event
{% enddocs %}

{% docs stg_deel_payroll_data_sync_hub__history_log_records__country %}
Country related to source and target providers. ISO 3166-1 alpha-2 code. FK for common.countries
{% enddocs %}

{% docs stg_deel_payroll_data_sync_hub__history_log_records__entity_name %}
Entity related with the record, a contract, a client, etc.
{% enddocs %}

{% docs stg_deel_payroll_data_sync_hub__history_log_records__event_kind %}
Type of event related with the record
{% enddocs %}

{% docs stg_deel_payroll_data_sync_hub__history_log_records__message %}
Short message describing the record
{% enddocs %}

{% docs stg_deel_payroll_data_sync_hub__history_log_records__source %}
Source provider of the record. From example, Deel sending data to PaySpace. Deel is the source
{% enddocs %}

{% docs stg_deel_payroll_data_sync_hub__history_log_records__status %}
Status of the record
{% enddocs %}

{% docs stg_deel_payroll_data_sync_hub__history_log_records__sync_mode %}
Synchronization mode of the record
{% enddocs %}

{% docs stg_deel_payroll_data_sync_hub__history_log_records__target %}
Target provider of the record. From example, Deel sending data to PaySpace. Payspace is the target
{% enddocs %}

{% docs stg_deel_payroll_data_sync_hub__history_log_records__created_at %}
Timestamp when the record was created
{% enddocs %}

{% docs stg_deel_payroll_data_sync_hub__history_log_records__updated_at %}
Timestamp when the record was last updated
{% enddocs %}

{% docs stg_deel_payroll_data_sync_hub__payroll_tracking_cycles_id %}
Reference to deel_payroll_control_center.payroll_tracking_cycles table
{% enddocs %}
