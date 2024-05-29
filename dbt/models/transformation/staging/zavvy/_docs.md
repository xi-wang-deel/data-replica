# stg_zavvy_company_user_role_card_levels

{% docs stg_zavvy_company_user_role_card_levels__assigned_by_company_user_id %}
The ID of the company user who assigned the role card level to another user
{% enddocs %}

{% docs stg_zavvy_company_user_role_card_levels__company_user_id %}
The ID of the company user to whom the role card level is assigned
{% enddocs %}

{% docs stg_zavvy_company_user_role_card_levels__company_user_role_card_level_id %}
THe unique key
{% enddocs %}

{% docs stg_zavvy_company_user_role_card_levels__role_card_id %}
The ID of the role card associated with the assigned role card level
{% enddocs %}

{% docs stg_zavvy_company_user_role_card_levels__role_card_level_id %}
The ID of the specific level within a role card assigned to the company user
{% enddocs %}

{% docs stg_zavvy_company_user_role_card_levels__should_skip_assignment_notification %}
A boolean flag indicating whether the assignment notification should be skipped for this role card level
{% enddocs %}

{% docs stg_zavvy_company_user_role_card_levels__created_at %}
The timestamp when the role card level assignment was created
{% enddocs %}

{% docs stg_zavvy_company_user_role_card_levels__finished_at %}
The timestamp when the role card level assignment was completed
{% enddocs %}

{% docs stg_zavvy_company_user_role_card_levels__updated_at %}
The timestamp when the role card level assignment was last updated
{% enddocs %}

{% docs stg_zavvy_company_user_role_card_levels___fivetran_synced %}
""
{% enddocs %}

# stg_zavvy__users

{% docs stg_zavvy__users__sendinblue_contact_id %}
The ID of the user in the Sendinblue contact management system
{% enddocs %}

{% docs stg_zavvy__users__user_id %}
A unique identifier for the user within the Zavvy system
{% enddocs %}

{% docs stg_zavvy__users__user_uuid %}
UUID for the user
{% enddocs %}

{% docs stg_zavvy__users__confirmation_token %}
A token used to confirm the user's email address
{% enddocs %}

{% docs stg_zavvy__users__email %}
The user's email address
{% enddocs %}

{% docs stg_zavvy__users__encrypted_password %}
The user's password stored in an encrypted format
{% enddocs %}

{% docs stg_zavvy__users__failed_attempts %}
The number of failed login attempts
{% enddocs %}

{% docs stg_zavvy__users__first_name %}
The user's first name
{% enddocs %}

{% docs stg_zavvy__users__last_name %}
The user's last name
{% enddocs %}

{% docs stg_zavvy__users__mailchimp_subscriber_hash %}
The Mailchimp subscriber hash for the user
{% enddocs %}

{% docs stg_zavvy__users__preferred_locale %}
The user's preferred locale for communication
{% enddocs %}

{% docs stg_zavvy__users__reset_password_token %}
A token used to reset the user's password
{% enddocs %}

{% docs stg_zavvy__users__sign_in_count %}
The total number of times the user has signed in
{% enddocs %}

{% docs stg_zavvy__users__unconfirmed_email %}
The user's email address that is yet to be confirmed
{% enddocs %}

{% docs stg_zavvy__users__unlock_token %}
A token used to unlock the user's account
{% enddocs %}

{% docs stg_zavvy__users__utm_campaign %}
The UTM campaign parameter associated with the user's account creation
{% enddocs %}

{% docs stg_zavvy__users__utm_content %}
The UTM content parameter associated with the user's account creation
{% enddocs %}

{% docs stg_zavvy__users__utm_medium %}
The UTM medium parameter associated with the user's account creation
{% enddocs %}

{% docs stg_zavvy__users__utm_source %}
The UTM source parameter associated with the user's account creation
{% enddocs %}

{% docs stg_zavvy__users__confirmation_sent_at %}
The timestamp when the confirmation email was sent
{% enddocs %}

{% docs stg_zavvy__users__confirmed_at %}
The timestamp when the user's email address was confirmed
{% enddocs %}

{% docs stg_zavvy__users__created_at %}
The timestamp when the user account was created
{% enddocs %}

{% docs stg_zavvy__users__current_sign_in_at %}
The timestamp of the user's most recent sign-in
{% enddocs %}

{% docs stg_zavvy__users__deleted_at %}
The timestamp when the user account was deleted
{% enddocs %}

{% docs stg_zavvy__users__last_sign_in_at %}
The timestamp of the user's previous sign-in before the most recent one
{% enddocs %}

{% docs stg_zavvy__users__locked_at %}
The timestamp when the user account was locked
{% enddocs %}

{% docs stg_zavvy__users__remember_created_at %}
The timestamp when the remember-me token was created
{% enddocs %}

{% docs stg_zavvy__users__reset_password_sent_at %}
The timestamp when the reset password email was sent
{% enddocs %}

{% docs stg_zavvy__users__updated_at %}
The timestamp when the user account was last updated
{% enddocs %}

{% docs stg_zavvy__users___fivetran_synced %}
""
{% enddocs %}

 # stg_zavvy__misc_company_administrative_infos

{% docs stg_zavvy__misc_company_administrative_infos__company_id %}
A unique identifier for the company within the Zavvy system
{% enddocs %}

{% docs stg_zavvy__misc_company_administrative_infos__misc_company_administrative_infos_id %}
The unique key
{% enddocs %}

{% docs stg_zavvy__misc_company_administrative_infos__is_paying %}
A boolean flag indicating whether the company is currently paying for services
{% enddocs %}

{% docs stg_zavvy__misc_company_administrative_infos__created_at %}
The timestamp when the miscellaneous administrative information record was created
{% enddocs %}

{% docs stg_zavvy__misc_company_administrative_infos__updated_at %}
The timestamp when the miscellaneous administrative information record was last updated
{% enddocs %}

{% docs stg_zavvy__misc_company_administrative_infos___fivetran_synced %}
""
{% enddocs %}

# stg_zavvy__feedback_cycle_company_users

{% docs stg_zavvy__feedback_cycle_company_users__company_user_id %}
A unique identifier for the company user participating in the feedback cycle
{% enddocs %}

{% docs stg_zavvy__feedback_cycle_company_users__created_by_feedback_cycle_participation_automation_id %}
The ID of the automation that created the feedback cycle participation record
{% enddocs %}

{% docs stg_zavvy__feedback_cycle_company_users__duplicated_from_id %}
The ID of the original feedback cycle participation record from which this record was duplicated
{% enddocs %}

{% docs stg_zavvy__feedback_cycle_company_users__feedback_cycle_company_user_id %}
The unique key
{% enddocs %}

{% docs stg_zavvy__feedback_cycle_company_users__feedback_cycle_id %}
A unique identifier for the feedback cycle in which the company user is participating
{% enddocs %}

{% docs stg_zavvy__feedback_cycle_company_users__created_at %}
The timestamp when the feedback cycle participation record was created
{% enddocs %}

{% docs stg_zavvy__feedback_cycle_company_users__deleted_at %}
The timestamp when the feedback cycle participation record was deleted
{% enddocs %}

{% docs stg_zavvy__feedback_cycle_company_users__updated_at %}
The timestamp when the feedback cycle participation record was last updated
{% enddocs %}

{% docs stg_zavvy__feedback_cycle_company_users___fivetran_synced %}
""
{% enddocs %}

# stg_zavvy__company_users

{% docs stg_zavvy__company_users__company_id %}
A unique identifier for the company within the Zavvy system
{% enddocs %}

{% docs stg_zavvy__company_users__company_user_id %}
The unique key
{% enddocs %}

{% docs stg_zavvy__company_users__invited_by_user_id %}
The ID of the user who invited this company user
{% enddocs %}

{% docs stg_zavvy__company_users__latest_analytics_company_user_snapshot_id %}
The ID of the latest analytics snapshot for this company user
{% enddocs %}

{% docs stg_zavvy__company_users__ms_bot_teams_channel_acc_id %}
The Microsoft Teams channel account ID for the user
{% enddocs %}

{% docs stg_zavvy__company_users__ms_teams_user_id %}
The Microsoft Teams user ID
{% enddocs %}

{% docs stg_zavvy__company_users__sendinblue_contact_id %}
The Sendinblue contact ID for the user
{% enddocs %}

{% docs stg_zavvy__company_users__slack_user_id %}
The Slack user ID
{% enddocs %}

{% docs stg_zavvy__company_users__user_id %}
A unique identifier for the user within the Zavvy system
{% enddocs %}

{% docs stg_zavvy__company_users__auto_generated_tz_name %}
The automatically generated timezone name for the user
{% enddocs %}

{% docs stg_zavvy__company_users__date_of_birth %}
The user's date of birth
{% enddocs %}

{% docs stg_zavvy__company_users__email %}
The user's email address
{% enddocs %}

{% docs stg_zavvy__company_users__invite_code %}
The invitation code sent to the user
{% enddocs %}

{% docs stg_zavvy__company_users__is_active_on_zavvy %}
A boolean flag indicating whether the user is active on Zavvy
{% enddocs %}

{% docs stg_zavvy__company_users__is_ms_teams_guest %}
A boolean flag indicating whether the user is a guest in Microsoft Teams
{% enddocs %}

{% docs stg_zavvy__company_users__job_title %}
The user's job title
{% enddocs %}

{% docs stg_zavvy__company_users__mailchimp_subscriber_hash %}
The Mailchimp subscriber hash for the user
{% enddocs %}

{% docs stg_zavvy__company_users__private_email %}
The user's private email address
{% enddocs %}

{% docs stg_zavvy__company_users__should_send_invitation %}
A boolean flag indicating whether an invitation should be sent to the user
{% enddocs %}

{% docs stg_zavvy__company_users__timezone_name %}
The user's timezone name
{% enddocs %}

{% docs stg_zavvy__company_users__work_email %}
The user's work email address
{% enddocs %}

{% docs stg_zavvy__company_users__active_on_zavvy_at %}
The timestamp when the user became active on Zavvy
{% enddocs %}

{% docs stg_zavvy__company_users__created_at %}
The timestamp when the user account was created
{% enddocs %}

{% docs stg_zavvy__company_users__delete_requested_at %}
The timestamp when the user account deletion was requested
{% enddocs %}

{% docs stg_zavvy__company_users__hire_date %}
The user's hire date
{% enddocs %}

{% docs stg_zavvy__company_users__hired_at %}
The timestamp when the user was hired
{% enddocs %}

{% docs stg_zavvy__company_users__invite_expires_at %}
The timestamp when the user's invitation expires
{% enddocs %}

{% docs stg_zavvy__company_users__last_invite_scheduled_at %}
The timestamp when the user's last invitation was scheduled
{% enddocs %}

{% docs stg_zavvy__company_users__soft_deleted_at %}
The timestamp when the user account was soft deleted
{% enddocs %}

{% docs stg_zavvy__company_users__termination_at %}
The timestamp when the user's employment was terminated
{% enddocs %}

{% docs stg_zavvy__company_users__updated_at %}
The timestamp when the user account was last updated
{% enddocs %}

{% docs stg_zavvy__company_users___fivetran_synced %}
""
{% enddocs %}

# stg_zavvy__company_sample_objects

{% docs stg_zavvy__company_sample_objects__company_id %}
A unique identifier for the company within the Zavvy
{% enddocs %}

{% docs stg_zavvy__company_sample_objects__objectable_id %}
A unique identifier for the object within the company
{% enddocs %}

{% docs stg_zavvy__company_sample_objects__sample_object_id %}
Unique key
{% enddocs %}

{% docs stg_zavvy__company_sample_objects__source_objectable_id %}
A unique identifier for the source object within the company
{% enddocs %}

{% docs stg_zavvy__company_sample_objects__objectable_type %}
The type of the object within the company
{% enddocs %}

{% docs stg_zavvy__company_sample_objects__source_objectable_type %}
The type of the source object within the company
{% enddocs %}

{% docs stg_zavvy__company_sample_objects__created_at %}
The timestamp when the sample object was created
{% enddocs %}

{% docs stg_zavvy__company_sample_objects___fivetran_synced %}
""
{% enddocs %}

# stg_zavvy__companies

{% docs stg_zavvy__companies__company_id %}
A unique identifier for the company within the Zavvy system
{% enddocs %}

{% docs stg_zavvy__companies__deel_organization_id %}
A unique identifier for the company within the Deel organization system
{% enddocs %}

{% docs stg_zavvy__companies__auto_generated_default_tz_name %}
The automatically generated default timezone name for the company
{% enddocs %}

{% docs stg_zavvy__companies__company_name %}
The name of the company
{% enddocs %}

{% docs stg_zavvy__companies__deel_environment_slug %}
The slug representing the Deel environment associated with the company
{% enddocs %}

{% docs stg_zavvy__companies__default_timezone_name %}
The default timezone name for the company
{% enddocs %}

{% docs stg_zavvy__companies__preferred_locale %}
The preferred locale for the company
{% enddocs %}

{% docs stg_zavvy__companies__created_at %}
The timestamp when the company record was created
{% enddocs %}

{% docs stg_zavvy__companies__switch_to_company_users_by_company_index_at %}
The timestamp when the company switched to using company users by company index
{% enddocs %}

{% docs stg_zavvy__companies__updated_at %}
The timestamp when the company record was last updated
{% enddocs %}

{% docs stg_zavvy__companies___fivetran_synced %}
""
{% enddocs %}

# stg_zavvy__assignments

{% docs stg_zavvy__assignments__assignable_id %}
A unique identifier for the assignable item
{% enddocs %}

{% docs stg_zavvy__assignments__assigned_by_company_user_id %}
The ID of the company user who assigned the item
{% enddocs %}

{% docs stg_zavvy__assignments__assignment_id %}
The unique key
{% enddocs %}

{% docs stg_zavvy__assignments__assignment_schedule_id %}
The ID of the schedule associated with the assignment
{% enddocs %}

{% docs stg_zavvy__assignments__cohort_id %}
The ID of the cohort to which the assignment belongs
{% enddocs %}

{% docs stg_zavvy__assignments__company_user_id %}
The ID of the company user to whom the assignment is given
{% enddocs %}

{% docs stg_zavvy__assignments__created_by_assignment_automation_id %}
The ID of the automation that created the assignment
{% enddocs %}

{% docs stg_zavvy__assignments__created_by_repetition_schedule_id %}
The ID of the repetition schedule that created the assignment.
{% enddocs %}

{% docs stg_zavvy__assignments__assignable_type %}
The type of the assignable item
{% enddocs %}

{% docs stg_zavvy__assignments__is_self_assignment %}
A boolean flag indicating whether the assignment is self-assigned
{% enddocs %}

{% docs stg_zavvy__assignments__repeat_due_date_reminder_in_unit %}
The number of units for repeating the due date reminder
{% enddocs %}

{% docs stg_zavvy__assignments__repeat_due_date_reminder_unit_slug %}
The unit of time for repeating the due date reminder
{% enddocs %}

{% docs stg_zavvy__assignments__should_send_due_date_reminder %}
A boolean flag indicating whether a due date reminder should be sent
{% enddocs %}

{% docs stg_zavvy__assignments__created_at %}
The timestamp when the assignment was created
{% enddocs %}

{% docs stg_zavvy__assignments__deactivated_at %}
The timestamp when the assignment was deactivated
{% enddocs %}

{% docs stg_zavvy__assignments__due_at %}
The timestamp when the assignment is due
{% enddocs %}

{% docs stg_zavvy__assignments__expires_at %}
The timestamp when the assignment expires
{% enddocs %}

{% docs stg_zavvy__assignments__updated_at %}
The timestamp when the assignment was last updated
{% enddocs %}

{% docs stg_zavvy__assignments___fivetran_synced %}
""
{% enddocs %}