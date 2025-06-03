# fact_third_party_entity_mappings

{% docs fact_third_party_entity_mappings__payroll_legal_entity_id %}
Primary key - The id of each legal entity in deal
{% enddocs %}

{% docs fact_third_party_entity_mappings__organization_id %}
Id of the organization to which this entity belongs. Every organization can have more than one entity
{% enddocs %}

{% docs fact_third_party_entity_mappings__third_party_id %}
Third Party ID
{% enddocs %}

{% docs fact_third_party_entity_mappings__experience_type %}
The experience type of the entity mapping
{% enddocs %}

{% docs fact_third_party_entity_mappings__is_archived %}
TRUE if the third party is archived
{% enddocs %}

{% docs fact_third_party_entity_mappings__is_mandatory_for_all_entities %}
TRUE if the third party is mandatory for all entities
{% enddocs %}

{% docs fact_third_party_entity_mappings__legal_entity_country_code %}
The country of legal entity
{% enddocs %}

{% docs fact_third_party_entity_mappings__legal_entity_name %}
The name of the legal entity
{% enddocs %}

{% docs fact_third_party_entity_mappings__unique_key %}
Table PK. It is the concat of third party id and entity id
{% enddocs %}

{% docs fact_third_party_entity_mappings__entity_mapping_created_at %}
The entity mapping created at timestamp
{% enddocs %}

{% docs fact_third_party_entity_mappings__entity_mapping_updated_at %}
The entity mapping updated at timestamp
{% enddocs %}

{% docs fact_third_party_entity_mappings__count_entities_per_country %}
The count of distinct active entities in that third party's country
{% enddocs %}