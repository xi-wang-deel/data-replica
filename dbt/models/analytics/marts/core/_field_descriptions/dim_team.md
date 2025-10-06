{% docs dim_team__team_id %}
Unique identifier of the team
{% enddocs %}

{% docs dim_team__team_owner_id %}
Id of the owner of the team - Profile id of the creator of the team
{% enddocs %}

{% docs dim_team__team_name %}
Name of the team
{% enddocs %}

{% docs dim_team__team_company %}
JSON format data for the Company details this team belongs to
{% enddocs %}

{% docs dim_team__team_team_countries_array %}
Team country extracted from the company JSON
{% enddocs %}

{% docs dim_team__team_country %}
Country of the team
{% enddocs %}

{% docs dim_team__team_pic_url %}
URL of the pic associated with the team
{% enddocs %}

{% docs dim_team__team_deel_fee_percent %}
Some teams have a percentage saas fee instead of being charged flat fee per contract, so this is where that’s configured
{% enddocs %}

{% docs dim_team__team_invoicereviewdays %}
Related to net x, as to when their invoices would be made available to be paid
{% enddocs %}

{% docs dim_team__team_is_auto_pay_enabled %}
True/False - True if Auto pay is enabled - does the team allow deel to automatically use a direct debit method to pay for their outstanding invoices without having to do it themselves
{% enddocs %}

{% docs dim_team__team_is_deel_shield %}
True/False - True if team is Deel shield
{% enddocs %}

{% docs dim_team__team_amount_flat %}
Saas flat fee for the team
{% enddocs %}

{% docs dim_team__team_amount_free %}
Saas free (trial) amount for the team
{% enddocs %}

{% docs dim_team__team_amount_per_contract %}
Saas fee amount per contract
{% enddocs %}

{% docs dim_team__team_amount_per_equipment %}
Saas fee amount per equipment
{% enddocs %}

{% docs dim_team__team_created_at %}
Timestamp - when the team was created
{% enddocs %}

{% docs dim_team__team_updated_at %}
Timestamp - when the team data was last updated
{% enddocs %}

