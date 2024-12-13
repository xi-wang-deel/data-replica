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

{% docs stg_deel_time_tracking__shifts__hourly_report_id %}
FK for hourly report
{% enddocs %}

{% docs stg_deel_time_tracking__shifts__approval_request_id %}
FK for approval requests
{% enddocs %}

{% docs stg_deel_time_tracking__shifts__submit_type %}
Source of the shift load (csv, clock, regular submission)
{% enddocs %}

{% docs stg_deel_time_tracking__shifts__calculated_payment %}
Payment due to the shift hours
{% enddocs %}

{% docs stg_deel_time_tracking__shifts__is_half_day %}
True if the shift is half day
{% enddocs %}

{% docs stg_deel_time_tracking__shifts__shift_date_utc_start_at %}
00:00 timestamp of the shift date, converted to UTC 
{% enddocs %}
