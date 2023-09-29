# stg_deel_time_tracking__shifts

{% docs stg_deel_time_tracking__shifts__shift_id %}
Shift Identifier table PK
{% enddocs %}

{% docs stg_deel_time_tracking__shifts__public_id %}
External id
{% enddocs %}

{% docs stg_deel_time_tracking__shifts__time_sheet_id %}
Reference to the time sheet this shift belongs
{% enddocs %}

{% docs stg_deel_time_tracking__shifts__shift_created_by %}
Link to the profile of the shift creator
{% enddocs %}

{% docs stg_deel_time_tracking__shifts__shift_description %}
Description of what was done on this shift
{% enddocs %}

{% docs stg_deel_time_tracking__shifts__time_sheet_status %}
Current status of the the time sheet, the initial state is normally waiting approval
{% enddocs %}

{% docs stg_deel_time_tracking__shifts__shift_type %}
Shift type will define the type of time entry i.e. regular, manual overtime, etc
{% enddocs %}

{% docs stg_deel_time_tracking__shifts__shift_total_hours %}
Sum of the total hours registered hours on this shift
{% enddocs %}

{% docs stg_deel_time_tracking__shifts__shift_total_break %}
Sum of the total breaks registered hours on this shift
{% enddocs %}

{% docs stg_deel_time_tracking__shifts__shift_total_worked_hours %}
Sum of the total worked registered hours on this shift
{% enddocs %}

{% docs stg_deel_time_tracking__shifts__shift_approval_due_date %}
Shift’s due date for approval
{% enddocs %}

{% docs stg_deel_time_tracking__shifts__shift_start_at %}
Shift start timestamp
{% enddocs %}

{% docs stg_deel_time_tracking__shifts__shift_end_at %}
Shift end timestamp
{% enddocs %}

{% docs stg_deel_time_tracking__shifts__shift_created_at %}
Shift creation date
{% enddocs %}

{% docs stg_deel_time_tracking__shifts__shift_last_updated_at %}
Shift last update date
{% enddocs %}

# stg_deel_time_tracking__contracts

{% docs stg_deel_time_tracking__contracts__internal_contract_id %}
Internal id and PK of the table
{% enddocs %}

{% docs stg_deel_time_tracking__contracts__contract_oid %}
The public contract id from backend
{% enddocs %}

{% docs stg_deel_time_tracking__contracts__employee_contract_id %}
Employee contract id for the eor contract
{% enddocs %}

{% docs stg_deel_time_tracking__contracts__legal_entity_id %}
Legal entity id on client’s organization
{% enddocs %}

{% docs stg_deel_time_tracking__contracts__icp_id %}
ICP id for the eor contract
{% enddocs %}

{% docs stg_deel_time_tracking__contracts__schedule_id %}
The id of the associated schedule
{% enddocs %}

{% docs stg_deel_time_tracking__contracts__rate_policy_id %}
The id of the associated rate policy
{% enddocs %}

{% docs stg_deel_time_tracking__contracts__contract_type %}
Contract type defined at contract creation
{% enddocs %}

{% docs stg_deel_time_tracking__contracts__contract_country %}
Country for this contract
{% enddocs %}

{% docs stg_deel_time_tracking__contracts__contract_hourly_rate %}
Hourly salary defined at contract creation
{% enddocs %}

{% docs stg_deel_time_tracking__contracts__is_hourly %}
Flag that is true when we are dealing with a hourly contract
{% enddocs %}

# stg_deel_time_tracking__time_sheets

{% docs stg_deel_time_tracking__time_sheets__time_sheet_internal_id %}
internal id
{% enddocs %}

{% docs stg_deel_time_tracking__time_sheets__time_sheet_external_id %}
external id
{% enddocs %}

{% docs stg_deel_time_tracking__time_sheets__contract_oid %}
the public contract id from backend
{% enddocs %}

{% docs stg_deel_time_tracking__time_sheets__time_sheet_status %}
Current status of the the time sheet, the initial state is normally waiting approval
{% enddocs %}

{% docs stg_deel_time_tracking__time_sheets__time_sheet_created_by %}
Link to the profile of the time sheet creator
{% enddocs %}

{% docs stg_deel_time_tracking__time_sheets__time_sheet_total_hours %}
Sum of the total hours registered hours on this time sheet
{% enddocs %}

{% docs stg_deel_time_tracking__time_sheets__time_sheet_total_break %}
Sum of the total breaks registered hours on this time sheet
{% enddocs %}

{% docs stg_deel_time_tracking__time_sheets__time_sheet_total_worked_hours %}
Sum of the total worked registered hours on this time sheet
{% enddocs %}

{% docs stg_deel_time_tracking__time_sheets__time_sheet_day %}
Representation of a day for the timesheet
{% enddocs %}

{% docs stg_deel_time_tracking__time_sheets__time_sheet_created_at %}
Entity creation date
{% enddocs %}

{% docs stg_deel_time_tracking__time_sheets__time_sheet_last_update_at %}
Entity last update date
{% enddocs %}