
# int_partnership_managers
{% docs int_partnership_managers__partnership_manager_id %}
The account owner's User ID if their department = 'Partnerships', otherwise the manager for the account's ref code
{% enddocs %}

{% docs int_partnership_managers__partnership_team_opportunity_id %}
The partnership opportunity associated with the account, if there is one
{% enddocs %}

{% docs int_partnership_managers__opportunity_team_partnership_manager_id %}
User ID of the team member with role 'Partner Manager' on the associated partnership opportunity, if there is one. 
Otherwise, the account owner ID if they have department = 'Partnerships', otherwise the manager for the account' ref 
code 
{% enddocs %}

{% docs int_partnership_managers__account_team_partnership_manager_id %}
User ID of the team member with role 'Partner Manager' on the account in question
{% enddocs %}

{% docs int_partnership_managers__true_partner_manager_id %}
Opportunity partnership manager ID if there is one, otherwise partnership manager ID for the account
{% enddocs %}
