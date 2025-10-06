# stg_deel_it_public__seat_assignments

{% docs stg_deel_it_public__seat_assignments__seat_assignment_id %}
Unique identifier for the seat assignment. Primary key for the seat_assignments table.
{% enddocs %}

{% docs stg_deel_it_public__seat_assignments__organization_contract_id %}
Foreign key linking to the organization contract this seat assignment belongs to.
{% enddocs %}

{% docs stg_deel_it_public__seat_assignments__user_id %}
Foreign key linking to the user who is assigned the seat.
{% enddocs %}

{% docs stg_deel_it_public__seat_assignments__contract_addon_id %}
Foreign key linking to the contract addon associated with this seat assignment.
{% enddocs %}

{% docs stg_deel_it_public__seat_assignments__assigned_by %}
ID of the user who assigned the seat to the user.
{% enddocs %}

{% docs stg_deel_it_public__seat_assignments__seat_assignment_status %}
Current status of the seat assignment (e.g., 'active', 'inactive', 'declined', 'pending').
{% enddocs %}

{% docs stg_deel_it_public__seat_assignments__deactivated_on %}
Date when the seat assignment was deactivated.
{% enddocs %}

{% docs stg_deel_it_public__seat_assignments__declined_at %}
Timestamp when the seat assignment was declined by the user.
{% enddocs %}

{% docs stg_deel_it_public__seat_assignments__assigned_at %}
Timestamp when the seat was assigned to the user.
{% enddocs %}

{% docs stg_deel_it_public__seat_assignments__active_on %}
Date when the seat assignment becomes active.
{% enddocs %}

{% docs stg_deel_it_public__seat_assignments__created_at %}
Timestamp when the seat assignment record was created.
{% enddocs %}

{% docs stg_deel_it_public__seat_assignments__created_by %}
ID of the user who created the seat assignment record.
{% enddocs %}

{% docs stg_deel_it_public__seat_assignments__updated_at %}
Timestamp when the seat assignment record was last updated.
{% enddocs %}

{% docs stg_deel_it_public__seat_assignments__updated_by %}
ID of the user who last updated the seat assignment record.
{% enddocs %}
