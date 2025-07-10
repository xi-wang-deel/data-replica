# stg_deel_legal_entity__employee_addresses

{% docs stg_deel_legal_entity__employee_addresses__employee_address_id %}
Table PK
{% enddocs %}

{% docs stg_deel_legal_entity__employee_addresses__employment_id %}
Reference to employment.employments table
{% enddocs %}

{% docs stg_deel_legal_entity__employee_addresses__home_address_id %}
Employee home address. Reference to public.addresses table
{% enddocs %}

{% docs stg_deel_legal_entity__employee_addresses__legal_entity_id %}
Reference to public.LegalEntities table
{% enddocs %}

{% docs stg_deel_legal_entity__employee_addresses__organization_id %}
Reference to public.organization table
{% enddocs %}

{% docs stg_deel_legal_entity__employee_addresses__public_id %}
Publicly accessible UUID for employee_addresses
{% enddocs %}

{% docs stg_deel_legal_entity__employee_addresses__work_address_id %}
Employee work address. Reference to public.addresses table
{% enddocs %}

{% docs stg_deel_legal_entity__employee_addresses__work_location_id %}
Employee Work location. Reference to public.entity_work_locations table
{% enddocs %}

{% docs stg_deel_legal_entity__employee_addresses__is_pending %}
EmployeeAddress is pending while we are confirming the associated taxes with this combination of work location and home address. 
So only non pending EmployeeAddresses have EmployeeAddressSubjectedTaxes.
{% enddocs %}

{% docs stg_deel_legal_entity__employee_addresses__created_at %}
Timestamp when the record was created
{% enddocs %}

{% docs stg_deel_legal_entity__employee_addresses__end_date %}
Date when work location or home address changed, or employee is terminated. If null, then employeeAddress is active.
{% enddocs %}

{% docs stg_deel_legal_entity__employee_addresses__start_date %}
Date when work location or home address changed, or employee is hired
{% enddocs %}

{% docs stg_deel_legal_entity__employee_addresses__updated_at %}
Timestamp when the record last updated
{% enddocs %}

{% docs stg_deel_legal_entity__employee_addresses__is_employee_address_active %}
TRUE for active employee address
{% enddocs %}
