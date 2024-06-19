
# int_contract_msa

{% docs int_contract_msa__msa_unique_key %}
Unique key consisting of the Contract ID and its corresponding MSA (Master Service Agreement)
{% enddocs %}

{% docs int_contract_msa__contract_id %}
Contract ID corresponding to the MSA
{% enddocs %}

{% docs int_contract_msa__msa_contract_id %}
ID of the MSA contract. Can be joined to stg_deel_public__contract. Not available for EOR MSA's.
{% enddocs %}

{% docs int_contract_msa__msa_document_id %}
Document ID of the MSA contract. Can be joined to stg_deel_public__supporting_legal_documents. Only available for IC (Shield) and EOR MSA's.
{% enddocs %}

{% docs int_contract_msa__is_offboarding_fee_required %}
Flag (T/F) whether MSA template is either deel_shield_msa or deel_msa_v202208. In both templates, offboarding fees are required.
{% enddocs %}

{% docs int_contract_msa__msa_admin_dash_link %}
URL of MSA contract on Admin.
{% enddocs %}

{% docs int_contract_msa__msa_has_attachment %}
Flag (T/F) whether there is an attachment to the latest MSA.
{% enddocs %}

{% docs int_contract_msa__msa_template_name %}
Name of the latest MSA template.
{% enddocs %}

{% docs int_contract_msa__msa_type %}
Type of MSA (shield_msa, eor_msa, gp_client_agreement, or peo_csa)
{% enddocs %}

{% docs int_contract_msa__msa_client_signed_at %}
Timestamp when the MSA was signed by client.
{% enddocs %}

{% docs int_contract_msa__msa_created_at %}
Timestamp when MSA was created
{% enddocs %}

{% docs int_contract_msa__msa_deel_signed_at %}
Timestamp when MSA was signed by Deel.
{% enddocs %}

{% docs int_contract_msa__msa_effective_date %}
Timestamp when the latest MSA is effective from.
{% enddocs %}

{% docs int_contract_msa__msa_updated_at %}
Timestamp when MSA was last updated
{% enddocs %}


