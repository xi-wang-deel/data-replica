# stg_api__mastertax_company_tax

{% docs stg_api__mastertax_company_tax__legal_entity_id %}
The ID of the entity in the MasterTax's system
{% enddocs %}

{% docs stg_api__mastertax_company_tax__ein %}
The tax registration number as provided by the agency to this entity
{% enddocs %}

{% docs stg_api__mastertax_company_tax__ein_type %}
Registration status - could be either of (Registered, Common Pay, Federal, Exempt, Reimbursable, 501 Alliance and Applied For)
{% enddocs %}

{% docs stg_api__mastertax_company_tax__legal_entity_name %}
Legal entity name in the MasterTax's system
{% enddocs %}

{% docs stg_api__mastertax_company_tax__file_name %}
The name of the reporting file in S3
{% enddocs %}

{% docs stg_api__mastertax_company_tax__tax_code %}
The tax code
{% enddocs %}

{% docs stg_api__mastertax_company_tax__tax_rate %}
Tax rate specific for the entity and tax code. 
Different entities may have different rates for the same tax code
{% enddocs %}

{% docs stg_api__mastertax_company_tax__tax_status %}
Status of the tax
{% enddocs %}

{% docs stg_api__mastertax_company_tax__unique_key %}
Table UK. It is the concat of entity ID and tax code
{% enddocs %}

{% docs stg_api__mastertax_company_tax__data_ingested_at %}
Timestamp of when the data was ingested in snowflake from S3
{% enddocs %}

{% docs stg_api__mastertax_company_tax__reporting_date %}
Reporting date
{% enddocs %}

{% docs stg_api__mastertax_company_tax__tax_name %}
Name of the tax
{% enddocs %}


