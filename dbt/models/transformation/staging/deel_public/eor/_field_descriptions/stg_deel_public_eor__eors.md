{% docs stg_deel_public_eor__eors__eor_id %}
Primary key for each record.
{% enddocs %}

{% docs stg_deel_public_eor__eors__pay_day %}
Day of the month on which payment is made
{% enddocs %}

{% docs stg_deel_public_eor__eors__is_internal %}
Flag indicating whether the EOR is for hiring internal Deel employees
{% enddocs %}

{% docs stg_deel_public_eor__eors__profile_id %}
Profile ID of the EOR - can be used to join dim_profile table.
{% enddocs %}

{% docs stg_deel_public_eor__eors__eor_taxdata_id %}
Tax Data ID of EOR Entity
{% enddocs %}

{% docs stg_deel_public_eor__eors__internal_name %}
Internal EOR name
{% enddocs %}

{% docs stg_deel_public_eor__eors__icp_id %}
ID of an ICP (In Country Partner).
{% enddocs %}

{% docs stg_deel_public_eor__eors__legal_entity_id %}
ID of the EOR legal entity - can be used to join dim_legal_entity table.
{% enddocs %}

{% docs stg_deel_public_eor__eors__billing_legal_entity_id %}
ID of the EOR billing legal entity - can be used to join dim_legal_entity table.
{% enddocs %}

{% docs stg_deel_public_eor__eors__country %}
Country where EOR operates / is registered.
{% enddocs %}

{% docs stg_deel_public_eor__eors__health_insurance_status %}
To deprecate? Investigate
{% enddocs %}

{% docs stg_deel_public_eor__eors__quote_currency %}
Quote currency scoped by EOR
{% enddocs %}

{% docs stg_deel_public_eor__eors__payroll_cycle_type %}
Payroll cycle type scoped by EOR - monthly or bimonthly.
{% enddocs %}

{% docs stg_deel_public_eor__eors__pay_day_type %}
Type of a pay day scoped by EOR - fixed or offset.
{% enddocs %}

{% docs stg_deel_public_eor__eors__signatory_position %}
EOR Signatory’s position at the EOR entity
{% enddocs %}

{% docs stg_deel_public_eor__eors__sample_ea_file_name %}
File name for EOR-specific Sample EA file. Scoped by EOR Entity
{% enddocs %}

{% docs stg_deel_public_eor__eors__original_eor_management_commission %}
EOR management commission - what % out of management fee goes to Deel.
{% enddocs %}

{% docs stg_deel_public_eor__eors__payment_due_day %}
Due day of a payment scoped by EOR
{% enddocs %}

{% docs stg_deel_public_eor__eors__first_payroll_lock %}
First payroll lock day.
{% enddocs %}

{% docs stg_deel_public_eor__eors__second_payroll_lock %}
Second payroll lock day (only for bimonthly cycle type).
{% enddocs %}

{% docs stg_deel_public_eor__eors__first_payroll_end %}
Payroll end day (only for bimonthly cycle type) - for monthly it's last day of the month.
{% enddocs %}

{% docs stg_deel_public_eor__eors__is_deel %}
Flag - is EOR a Deel entity.
{% enddocs %}

{% docs stg_deel_public_eor__eors__is_affiliate %}
Flag - is EOR an affiliate.
{% enddocs %}

{% docs stg_deel_public_eor__eors__is_enabled %}
Flag indicates if EOR is currently active - can be used to hire employees.
{% enddocs %}

{% docs stg_deel_public_eor__eors__has_health_insurance %}
Investigate. This is all null, but original doc is: "Info about health insurance offered by EOR - enabled or disabled."
{% enddocs %}

{% docs stg_deel_public_eor__eors__is_deposit_accrual_enabled %}
Flag that informs if deposit can be accrued over some number of months.
{% enddocs %}

{% docs stg_deel_public_eor__eors__is_invoice_breakdown_enabled %}
Flag that informs if invoice breakdown is enabled.
{% enddocs %}

{% docs stg_deel_public_eor__eors__is_countersign_enabled %}
Flag indicating if auto-countersign flow for amendments is enabled for the EOR
{% enddocs %}

{% docs stg_deel_public_eor__eors__is_auto_quote_validation_enabled %}
Flag indicating whether auto quote validation is enabled for the EOR entity
{% enddocs %}

{% docs stg_deel_public_eor__eors__auto_quote_validation_enabled_at %}
Timestamp when auto quote validation was enabled for the EOR entity
{% enddocs %}

{% docs stg_deel_public_eor__eors__team_id %}
Team ID of EOR
{% enddocs %}

{% docs stg_deel_public_eor__eors__has_work_visa %}
TBD; Presumably indicates if the EOR offers work visas
{% enddocs %}

{% docs stg_deel_public_eor__eors__is_deel_or_affiliate %} 
is_deel = true or is_affiliate = true 
{% enddocs %}

{% docs stg_deel_public_eor__eors__last_health_provider_id %}
ID of last health provider EOR enrolled
{% enddocs %}

{% docs stg_deel_public_eor__eors__is_employee_agreement_countersign_enabled %} 
Controls the automatic countersignature by Deel on the Employment Agreement docs 
{% enddocs %}

{% docs stg_deel_public_eor__eors__odp_payment_processing_sla %} 
Number of days estimated between PRM requests the payment (payout) to payment is made
{% enddocs %}

{% docs stg_deel_public_eor__eors__odp_payment_settlement_sla %} 
Number of days estimated between payment is made to money arrives in the employee’s bank account.
{% enddocs %}

{% docs stg_deel_public_eor__eors__odp_payroll_processing_sla %} 
Number of days estimated between client request to PRM issues the invoice
{% enddocs %}