# looker_contract_role_group_pricing

{% docs data_team__looker_contract_role_group_pricing__role_group_pricing_id %}
    A sequential number, manually generated to uniquely identify a Looker role group pricing record.
{% enddocs %}

{% docs data_team__looker_contract_role_group_pricing__looker_contract_id %}
    The Identifier of the Looker contract associated to the role pricing record.
{% enddocs %}

{% docs data_team__looker_contract_role_group_pricing__role_group %}
    A string value containing the role group to which the pricing is applied.
{% enddocs %}

{% docs data_team__looker_contract_role_group_pricing__commitment_amount %}
    The number of users in the contract commitment that should have the role.
{% enddocs %}

{% docs data_team__looker_contract_role_group_pricing__commitment_unit_price %}
    Price per user that has the role.
{% enddocs %}

{% docs data_team__looker_contract_role_group_pricing__commitment_total_price %}
    Total price of the users by role commitment in the contract. Defined by 
    commitment_amount * commitment_unit_price = commitment_total_price.
{% enddocs %}