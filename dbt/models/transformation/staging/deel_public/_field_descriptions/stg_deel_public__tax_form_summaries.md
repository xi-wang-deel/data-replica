# stg_deel_public_tax_form_summaries

{% docs deel_public_tax_form_summaries__tax_form_summary_id %}
Primary key - unique id
{% enddocs %}

{% docs deel_public_tax_form_summaries__legal_entity_id %}
ID of the legal entity
{% enddocs %}

{% docs deel_public_tax_form_summaries__contractor_id %}
Id of the contractor
{% enddocs %}

{% docs deel_public_tax_form_summaries__updated_at %}
The timestamp at which the record was updated
{% enddocs %}

{% docs deel_public_tax_form_summaries__year %}
The tax year
{% enddocs %}

{% docs deel_public_tax_form_summaries__is_1099_required %}
Is the 1099 tax form required
{% enddocs %}

{% docs deel_public_tax_form_summaries__created_at %}
Timestamp of the creation of the record
{% enddocs %}

{% docs deel_public_tax_form_summaries__yearly_tax_amount_usd %}
The yearly tax amount in USD - taxable.
{% enddocs %}

{% docs deel_public_tax_form_summaries__extra_amount_usd %}
The extra amount(manually added) - taxable.
{% enddocs %}

{% docs deel_public_tax_form_summaries__required_tax_form %}
What is the type of tax form which is required for this contractor for this legal entity.
{% enddocs %}

{% docs deel_public_tax_form_summaries__status %}
Status of tax form, NONEXISTING if was not filled at all, EXPIRED existing form is not updated to current year, SUBMITTED created or updated to current year
{% enddocs %}

{% docs deel_public_tax_form_summaries__is_shielded %}
Flags if if any of contracts under tax form is shielded
{% enddocs %}