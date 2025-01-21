# stg_hofy_s3__inspections

{% docs stg_hofy_s3__inspections__assignment_id %}
UUID for the assignment that was being inspected
{% enddocs %}

{% docs stg_hofy_s3__inspections__id %}
Primary Key for the inspection
{% enddocs %}

{% docs stg_hofy_s3__inspections__item_id %}
UUID for the item being inspected
{% enddocs %}

{% docs stg_hofy_s3__inspections__public_id %}
Public ID for the item being inspected as shown on the admin panel
{% enddocs %}

{% docs stg_hofy_s3__inspections__activation_lock_removal_status %}
Whether the activation lock was removed as part of this inspection
{% enddocs %}

{% docs stg_hofy_s3__inspections__damage_note %}
Free hand notes about damage observed during the inspection
{% enddocs %}

{% docs stg_hofy_s3__inspections__damaged_parts %}
List of parts identified as damaged during the inspection
{% enddocs %}

{% docs stg_hofy_s3__inspections__damaged_parts_note %}
Free hand notes about damage for each damaged part
{% enddocs %}

{% docs stg_hofy_s3__inspections__device_check_status %}
Overall status on device checks, says whether they have all been completed yet
{% enddocs %}

{% docs stg_hofy_s3__inspections__grade %}
The item quality grade at the time of the inspection
{% enddocs %}

{% docs stg_hofy_s3__inspections__is_latest_item_grading %}
Whether the current grade of the item matches what was found in this historic inspection. Note that item grades are set three ways - (1) when originally procured (2) during inspections and (3) during upgrades such as adding a new charger
{% enddocs %}

{% docs stg_hofy_s3__inspections__is_missing_original_packaging %}
Whether the item is missing its original packaging
{% enddocs %}

{% docs stg_hofy_s3__inspections__missing_parts %}
List of missing parts
{% enddocs %}

{% docs stg_hofy_s3__inspections__missing_parts_note %}
Free hand notes about each missing part
{% enddocs %}

{% docs stg_hofy_s3__inspections__org_mdm_removal_status %}
Whether the MDM software has been removed
{% enddocs %}

{% docs stg_hofy_s3__inspections__status %}
Overall status of the inspection (pending, completed)
{% enddocs %}

{% docs stg_hofy_s3__inspections__user_account_removal_status %}
Whether the user account has been removed from the device
{% enddocs %}

{% docs stg_hofy_s3__inspections__activation_lock_removal_status_updated_at %}
Whether the activation lock has been removed from the device
{% enddocs %}

{% docs stg_hofy_s3__inspections__completed_at %}
When the inspection was completed
{% enddocs %}

{% docs stg_hofy_s3__inspections__device_check_status_updated_at %}
Last update timestamp for the inspection
{% enddocs %}

{% docs stg_hofy_s3__inspections__in_progress_at %}
When the inspection started 
{% enddocs %}

{% docs stg_hofy_s3__inspections__org_mdm_removal_status_updated_at %}
Last time we updated the MDM removal status
{% enddocs %}

{% docs stg_hofy_s3__inspections__pending_at %}
When the inspection was ready to being
{% enddocs %}

{% docs stg_hofy_s3__inspections__status_updated_at %}
Last time any status on the inspection was updated
{% enddocs %}

{% docs stg_hofy_s3__inspections__user_account_removal_status_updated_at %}
Last time we updated the user account removal status
{% enddocs %}

{% docs stg_hofy_s3__inspections__pin_lock_removal_status %}
Status of PIN lock removal
{% enddocs %}
