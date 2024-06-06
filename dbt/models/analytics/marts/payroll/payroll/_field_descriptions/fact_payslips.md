

# fact_payslips.sql

{% docs fact_payslips__payslip_type %}
The payslip contract type. Could be EOR, GP, PEO or HRIS
{% enddocs %}

{% docs fact_payslips__payslip_publishing_status %}
The publishing status of payslips comparing the expecting publishing date with the actual published date
{% enddocs %}

{% docs fact_payslips__bot_approved_at %}
The approval date of the payslip when it is approved by the bot. The bot approver has a negative user_id 
{% enddocs %}

{% docs fact_payslips__manual_approved_at %}
The approval date of the payslip when it is approved by a person. The human approver has a positive user_id 
{% enddocs %}

{% docs fact_payslips__last_published_payslip_uploaded_at %}
The last payslip published date for each contract ID 
{% enddocs %}

{% docs fact_payslips__payslip_publishing_datediff %}
Number of days between the expected publishing date and the date it was published. A positive number indicates that it was published before the deadline
{% enddocs %}

{% docs fact_payslips__days_till_expected_payslip_publishing %}
Difference in days between the publishing deadline and the current day
{% enddocs %}

{% docs fact_payslips__count_approver %}
Number of payslip approvers
{% enddocs %}

{% docs fact_payslips__contract_oid %}
Contract OID. FK for multiples tables
{% enddocs %}

{% docs fact_payslips__contract_id %}
Contract ID. FK for multiples tables. It is a coalesce of all types of contract id in the payslip model (eor, gp, hris and peo contract id)
{% enddocs %}

{% docs fact_payslips__is_missing_contract_id %}
TRUE if the payslip ID in data source does not have a contract id 
{% enddocs %}

{% docs fact_payslips__is_deleted_contract_id %}
TRUE if the contract ID of the payslip is an deleted contract in the contract models 
{% enddocs %}
