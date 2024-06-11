# stg_deel_public__eor_sow_qes

{% docs stg_deel_public__eor_sow_qes__qes_db_id %}
Auto increment primary key of this table
{% enddocs %}

{% docs stg_deel_public__eor_sow_qes__qes_id %}
QES ID - only applicable for on platform flow
{% enddocs %}

{% docs stg_deel_public__eor_sow_qes__eor_sow_id %}
SOW ID - foreign key to eor_sow table
{% enddocs %}

{% docs stg_deel_public__eor_sow_qes__qes_verification_program_id %}
ID of QES verification program - foreign key to qes_verification_programs table
{% enddocs %}

{% docs stg_deel_public__eor_sow_qes__qes_status %}
Current status of QES - only applicable for on platform flow
{% enddocs %}

{% docs stg_deel_public__eor_sow_qes__created_at %}
Timestamp when QES record was created
{% enddocs %}

{% docs stg_deel_public__eor_sow_qes__updated_at %}
Timestamp when QES record was last updated
{% enddocs %}

{% docs stg_deel_public__eor_sow_qes__fivetran_synced %}
Timestamp when QES record was synced in fivetran
{% enddocs %}

{% docs stg_deel_public__eor_sow_qes__is_on_platform %}
Flag T/F indicating if QES is on platform
{% enddocs %}

{% docs stg_deel_public__eor_sow_qes__is_off_platform %}
Flag T/F indicating if QES is off platform
{% enddocs %}