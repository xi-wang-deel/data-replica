# stg_netsuite_deel__invoice_events

{% docs stg_netsuite_deel__invoice_events__event_id %}
public key for event_id
{% enddocs %}

{% docs stg_netsuite_deel__invoice_events__invoice_event_id %}
PK of this table
{% enddocs %}

{% docs stg_netsuite_deel__invoice_events__invoice_id %}
Invoice_od from public.invoice
{% enddocs %}

{% docs stg_netsuite_deel__invoice_events__error %}
Meta data for error messages from migration
{% enddocs %}

{% docs stg_netsuite_deel__invoice_events__event %}
meta data about the invoice event 
{% enddocs %}

{% docs stg_netsuite_deel__invoice_events__invoice_domain %}
Domain attributed to invoice:
EOR
WEWORK
CONSULTING_SERVICES
FINTECH
MANAGED_HR
US_PAYROLL
PAYGROUP
MOBILITY
PEO
PARTNERSHIPS
HEALTH_INSURANCE
ENTITY_SETUP_SERVICE
SHIELD
GP
DEEL_ENGAGE
BACKGROUND_CHECK
IC
HOFY_EQUIPMENT
OFFICE_SOLUTION_SERVICES
EQUITY_SERVICES
TRAVEL_INSURANCE
OTHER
{% enddocs %}

{% docs stg_netsuite_deel__invoice_events__invoice_status %}
Status of underlying status as seen in public.invoice:
PROCESSING
CREDITED
PAID
VOIDED
ISSUED
DRAFT
REFUNDED
{% enddocs %}

{% docs stg_netsuite_deel__invoice_events__reason %}
Reasoning for invoice_event
{% enddocs %}

{% docs stg_netsuite_deel__invoice_events__status %}
Status of migration:
SKIPPED
FAILED
CONSUMED
{% enddocs %}

{% docs stg_netsuite_deel__invoice_events__created_at %}
Created date for the invoice event
{% enddocs %}

{% docs stg_netsuite_deel__invoice_events__updated_at %}
Date record was updated
{% enddocs %}

{% docs stg_netsuite_deel__invoice_events___fivetran_synced %}
Fivetran synced timestamp
{% enddocs %}
