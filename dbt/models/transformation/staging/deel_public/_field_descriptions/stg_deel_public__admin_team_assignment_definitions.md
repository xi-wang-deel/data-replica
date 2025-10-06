# stg_deel_public__admin_team_assignment_definitions

{% docs stg_deel_public__admin_team_assignment_definitions__admin_team_id %}
Unique ID of the team, linked to stg_deel_public__teams
{% enddocs %}

{% docs stg_deel_public__admin_team_assignment_definitions__assignment_id %}
Unique ID of the model
{% enddocs %}

{% docs stg_deel_public__admin_team_assignment_definitions__is_required_for_country_assignments %}
Indicates whether the assignment is required for country assignments. This means there must be a profile assigned to this role on each country.
{% enddocs %}

{% docs stg_deel_public__admin_team_assignment_definitions__is_required_for_eor_entity_assignments %}
Indicates whether the assignment is required for EOR Entity assignments. This means there must be a profile assigned to this role on each EOR entity.
{% enddocs %}

{% docs stg_deel_public__admin_team_assignment_definitions__is_required_for_gp_entity_assignments %}
Indicates whether the assignment is required for GP Entity assignments. This means there must be a profile assigned to this role on each GP entity.
{% enddocs %}

{% docs stg_deel_public__admin_team_assignment_definitions__assignment_name %}
Name of the assignment eg Payroll Regional Lead, Legal - MSA, Mobility Regional Lead
{% enddocs %}

{% docs stg_deel_public__admin_team_assignment_definitions__assignment_category %}
Inferred category of the assignment. Uses a custom mapping on the assignment name to determine the category.
Options are; payroll, finance, mobility, hrx, legal, treasury, customer_support, fintech.
{% enddocs %}

{% docs stg_deel_public__admin_team_assignment_definitions__mandatory_countries %}
Array of countries for which this role is mandatory. If empty then default is all countries
{% enddocs %}

{% docs stg_deel_public__admin_team_assignment_definitions__non_mandatory_countries %}
Array of countries for which this role is available. If empty then default is all countries
{% enddocs %}

{% docs stg_deel_public__admin_team_assignment_definitions__created_at %}
Timestamp when the assignment definition was created
{% enddocs %}

{% docs stg_deel_public__admin_team_assignment_definitions__updated_at %}
Timestamp when the assignment definition was updated
{% enddocs %}
