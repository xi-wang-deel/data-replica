# stg_sentry__project_user

{% docs stg_sentry__project_user__pk %}
Surrogate PK for the user within the Sentry project. This ID is used to track individual users and their related activities in the project.
{% enddocs %}

{% docs stg_sentry__project_user__project_user_id %}
Unique identifier for the user within the Sentry project. This ID is used to track individual users and their related activities in the project.
{% enddocs %}

{% docs stg_sentry__project_user___fivetran_id %}
Unique identifier for the record as managed by Fivetran. This ID is used for tracking and syncing the data between the source system and the data warehouse.
{% enddocs %}

{% docs stg_sentry__project_user__project_id %}
Unique identifier for the Sentry project associated with the user. This ID links the user to the specific project they are part of.
{% enddocs %}

{% docs stg_sentry__project_user__project_user_ip_address %}
The IP address from which the user accessed the Sentry project. This field helps to track the geographic origin of user activity.
{% enddocs %}

{% docs stg_sentry__project_user__project_user_tag_value %}
The value associated with any tags assigned to the user. This could represent user roles, permissions, or other categorizations within the project.
{% enddocs %}

{% docs stg_sentry__project_user__project_user_avatar_url %}
The URL of the user's avatar image. This field points to the image associated with the user's profile in the Sentry project.
{% enddocs %}

{% docs stg_sentry__project_user__project_user_email %}
The email address associated with the user. This field stores the user's contact information for communication or identification purposes.
{% enddocs %}

{% docs stg_sentry__project_user__project_user_name %}
The name of the user associated with the Sentry project. This could be the user's full name or a username, depending on the system configuration.
{% enddocs %}

{% docs stg_sentry__project_user__project_user_hash %}
A hashed representation of the user's identifier or email. This field is used to anonymize user data while maintaining uniqueness for identification.
{% enddocs %}

{% docs stg_sentry__project_user___fivetran_deleted %}
A boolean indicator (TRUE/FALSE) that specifies whether the record has been deleted in the source system. This field is managed by Fivetran to track deletions.
{% enddocs %}

{% docs stg_sentry__project_user___fivetran_synced %}
A timestamp indicating the last time this record was successfully synced by Fivetran. This is used to track the currency of the data.
{% enddocs %}
