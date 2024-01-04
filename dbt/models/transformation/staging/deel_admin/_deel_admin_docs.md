# stg_deel_admin__profile_notes

{% docs stg_deel_admin__profile_notes__profile_note_id %}
Unique id for each row
{% enddocs %}

{% docs stg_deel_admin__profile_notes__profile_id %}
Id for the contractor/employee profile
{% enddocs %}

{% docs stg_deel_admin__profile_notes__eor_contract_id %}
Id for the EORContract which the employee belongs to. 
Sometimes we have contracts which may have notes added to it but the employee has not created a profile yet. 
Therefore Profile ID can not be used so EOR Contract Id was added instead
{% enddocs %}

{% docs stg_deel_admin__profile_notes__reporter_id %}
Person who left the note - can be joined to dim_user table and is compatible with other contract types.
{% enddocs %}

{% docs stg_deel_admin__profile_notes__backend_reporter_id %}
Person who left the note. Specific to this table, and not intended for joining to other tables.
{% enddocs %}

{% docs stg_deel_admin__profile_notes__reporter_email %}
Email address of the person who left the note.
{% enddocs %}

{% docs stg_deel_admin__profile_notes__note_text %}
Content of the note.
{% enddocs %}

{% docs stg_deel_admin__profile_notes__can_delete %}
Field to allow or deny the record to be removed.
{% enddocs %}

{% docs stg_deel_admin__profile_notes__can_update %}
Field to allow or deny the record to be updated.
{% enddocs %}

{% docs stg_deel_admin__profile_notes__profile_note_values %}
Raw JSON containing other data on the Profile Note.
{% enddocs %}

# stg_deel_admin__payments_transaction_info

{% docs stg_deel_admin__payments_transaction_info__payments_transaction_id %}
Primary key. References payments.transaction.id
{% enddocs %}

{% docs stg_deel_admin__payments_transaction_info__payment_type %}
Payment transaction type currently manually defined by fintech: 
client_payment, returned_withdrawal, treasury_transaction, returned_eor, not_specified, or other
{% enddocs %}

{% docs stg_deel_admin__payments_transaction_info__review_status %}
Review status:
in_progress, skipped, pending, or completed
{% enddocs %}
