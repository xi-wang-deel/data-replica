# stg_deel_public__contract_work_location_addresses

{% docs stg_deel_public__contract_work_location_addresses__contract_id %}
FK to contracts table. Which contract is this work location related to.
{% enddocs %}

{% docs stg_deel_public__contract_work_location_addresses__organization_id %}
Organization ID, FK to organizations table.
{% enddocs %}

{% docs stg_deel_public__contract_work_location_addresses__contract_work_location_address_id %}
PK of the table.
{% enddocs %}

{% docs stg_deel_public__contract_work_location_addresses__remote_address_id %}
FK to addresses table. This address is valid when work_location_address_type is REMOTE.
{% enddocs %}

{% docs stg_deel_public__contract_work_location_addresses__entity_address_id %}
FK to entity_addresses table. This value is valid when type is OFFICE, legal entities addresses are saved on a different table than regular addresses.
{% enddocs %}

{% docs stg_deel_public__contract_work_location_addresses__work_location_address_type %}
Work Location type (REMOTE, OFFICE)
{% enddocs %}

{% docs stg_deel_public__contract_work_location_addresses__is_active %}
Active boolean to determine/fetch active work locations per contract.
{% enddocs %}

{% docs stg_deel_public__contract_work_location_addresses__end_date %}
end date of the work location, can be backdated
{% enddocs %}

{% docs stg_deel_public__contract_work_location_addresses__effective_date %}
start date of the work location, can be backdated
{% enddocs %}

{% docs stg_deel_public__contract_work_location_addresses__updated_at %}
Last update date
{% enddocs %}

{% docs stg_deel_public__contract_work_location_addresses__created_at %}
Creation date
{% enddocs %}
