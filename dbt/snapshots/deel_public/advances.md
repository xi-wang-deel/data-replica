{% docs deel_public_advances__id %}
Primary key
{% enddocs %}

{% docs deel_public_advances__profileid %}
References public.profile.id where profile_type = 'contractor'
{% enddocs %}

{% docs deel_public_advances__automationruleid %}
References public.automationrules.id
{% enddocs %}

{% docs deel_public_advances__status %}
status: new, pending, declined, active, overdue, lost, paid

Every time an IC opens advance page we create an advance in status "new".
Every time IC changes amount on the screen, we create a new advance with status "new".
The next status could be "active", and it means the IC took the advance.
The old advance gets deleted in postgres. Even when changing to "active" we re-create the advance, so there is always a new ID involved.
Thus, there is always a max of 1 row per IC with status = new.
{% enddocs %}

{% docs deel_public_advances__approvalrequiredreason %}
reason that manual approval is required
{% enddocs %}

{% docs deel_public_advances__agreedat %}
timestamp when contractor agreed advance contract
{% enddocs %}

{% docs deel_public_advances__pendingat %}
timestamp when advance sent to review
{% enddocs %}

{% docs deel_public_advances__approvedat %}
timestamp when advance approved
{% enddocs %}

{% docs deel_public_advances__settledat %}
timestamp when advance is settled
{% enddocs %}

{% docs deel_public_advances__declinedat %}
timestamp when advance is declined
{% enddocs %}

{% docs deel_public_advances__duedate %}
timestamp when advance should be repaid
{% enddocs %}

{% docs deel_public_advances__createdat %}
Timestamp when the advance record was created
{% enddocs %}

{% docs deel_public_advances__updatedat %}
Timestamp when the advance record was last updated
{% enddocs %}

{% docs deel_public_advances___fivetran_deleted %}
Whether or not the record has been deleted via Fivetran
{% enddocs %}

{% docs deel_public_advances___fivetran_synced %}
Timestamp when the record was synced via Fivetran
{% enddocs %}
