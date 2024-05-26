
# EOR Incorrect Quote Validation Reports

{% docs eor_incorrect_quote_validation_reports__contract_id_first_created_after_report %}
Contract ID of the first contract created by client after submitting the incorrect quote validation report.
{% enddocs %}

{% docs eor_incorrect_quote_validation_reports__contract_oid_first_created_after_report %}
Contract OID of the first contract created by client after submitting the incorrect quote validation report.
{% enddocs %}

{% docs eor_incorrect_quote_validation_reports__eor_contract_id_first_created_after_report %}
EOR Contract ID of the first contract created by client after submitting the incorrect quote validation report.
{% enddocs %}

{% docs eor_incorrect_quote_validation_reports__time_from_report_to_first_contract_creation_minutes %}
Minutes between submitting the incorrect quote validation report and creation of the first contract created by client after the report.
{% enddocs %}

{% docs eor_incorrect_quote_validation_reports__was_contract_creation_completed %}
Boolean indicating if the contract being created upon submission of the incorrect quote validation report was finished being created.
This assumes that if the first contract created after the report was created less than an hour after, then it must be the same contract
that was being created.
{% enddocs %}

{% docs eor_incorrect_quote_validation_reports__contract_first_created_after_report_at %}
Contract creation timestamp of the first contract created by client after submitting the incorrect quote validation report.
{% enddocs %}
