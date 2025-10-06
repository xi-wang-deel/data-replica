# stg_sentry__project

{% docs stg_sentry__project__organization_id %}
Unique identifier for the organization associated with the project.
{% enddocs %}

{% docs stg_sentry__project__project_id %}
Unique identifier for the project within the Sentry system.
{% enddocs %}

{% docs stg_sentry__project__project_name %}
The name of the project as defined in Sentry.
{% enddocs %}

{% docs stg_sentry__project__project_platform %}
The platform or technology stack associated with the project (e.g., Python, JavaScript).
{% enddocs %}

{% docs stg_sentry__project__project_grouping_config %}
Configuration settings related to how issues are grouped within the project.
{% enddocs %}

{% docs stg_sentry__project__project_slug %}
A URL-friendly identifier for the project.
{% enddocs %}

{% docs stg_sentry__project__project_organization_slug %}
A URL-friendly identifier for the organization associated with the project.
{% enddocs %}

{% docs stg_sentry__project__project_status %}
The current status of the project (e.g., active, archived).
{% enddocs %}

{% docs stg_sentry__project__project_avatar_type %}
Type of avatar assigned to the project (e.g., letter, image).
{% enddocs %}

{% docs stg_sentry__project__project_security_token %}
Security token associated with the project for API interactions.
{% enddocs %}

{% docs stg_sentry__project__project_secondary_grouping_config %}
Additional configuration for secondary issue grouping within the project.
{% enddocs %}

{% docs stg_sentry__project__project_latest_release_version %}
The version of the latest release associated with the project.
{% enddocs %}

{% docs stg_sentry__project__project_subject_template %}
Template used for the subject line in notifications related to the project.
{% enddocs %}

{% docs stg_sentry__project__project_options_filters_releases %}
Filters applied to releases within the project settings.
{% enddocs %}

{% docs stg_sentry__project__project_color %}
The color associated with the project in the Sentry interface.
{% enddocs %}

{% docs stg_sentry__project__project_digests_max_delay %}
Maximum delay for digest email notifications for the project.
{% enddocs %}

{% docs stg_sentry__project__project_processing_issue %}
Indicates if there are any processing issues with the project.
{% enddocs %}

{% docs stg_sentry__project__project_resolve_age %}
The age at which issues are automatically resolved in the project.
{% enddocs %}

{% docs stg_sentry__project__project_digests_min_delay %}
Minimum delay for digest email notifications for the project.
{% enddocs %}

{% docs stg_sentry__project__project_secondary_grouping_expiry %}
Expiry time for secondary issue grouping configurations.
{% enddocs %}

{% docs stg_sentry__project__has_session %}
Indicates if the project has session data enabled.
{% enddocs %}

{% docs stg_sentry__project__is_bookmarked %}
Indicates if the project is bookmarked by the user.
{% enddocs %}

{% docs stg_sentry__project__scrub_ip_address %}
Indicates if IP addresses are scrubbed from events in the project.
{% enddocs %}

{% docs stg_sentry__project__has_profile %}
Indicates if the project has profile data enabled.
{% enddocs %}

{% docs stg_sentry__project__options_sentry_replay_hydration_error_issues %}
Configuration for handling replay hydration error issues in the project.
{% enddocs %}

{% docs stg_sentry__project__options_sentry_csp_ignored_sources_defaults %}
Default ignored sources for Content Security Policy violations.
{% enddocs %}

{% docs stg_sentry__project__is_internal %}
Indicates if the project is marked as internal.
{% enddocs %}

{% docs stg_sentry__project__verify_ssl %}
Indicates if SSL verification is enabled for the project.
{% enddocs %}

{% docs stg_sentry__project__has_minified_stack_trace %}
Indicates if the project supports minified stack traces.
{% enddocs %}

{% docs stg_sentry__project__options_filters_react_hydration_errors %}
Filters applied to React hydration error issues in the project.
{% enddocs %}

{% docs stg_sentry__project__has_feedback %}
Indicates if the project supports user feedback.
{% enddocs %}

{% docs stg_sentry__project__first_transaction_event %}
Timestamp of the first transaction event recorded for the project.
{% enddocs %}

{% docs stg_sentry__project__has_access %}
Indicates if the user has access to the project.
{% enddocs %}

{% docs stg_sentry__project__options_filters_chunk_load_error %}
Filters applied to chunk load error issues in the project.
{% enddocs %}

{% docs stg_sentry__project__data_scrubber_default %}
Indicates if default data scrubbing rules are applied to the project.
{% enddocs %}

{% docs stg_sentry__project__is_public %}
Indicates if the project is public.
{% enddocs %}

{% docs stg_sentry__project__scrape_javascript %}
Indicates if JavaScript source maps are scraped for the project.
{% enddocs %}

{% docs stg_sentry__project__options_sentry_feedback_user_report_notifications %}
Configuration for user report notifications in the project.
{% enddocs %}

{% docs stg_sentry__project__options_sentry_feedback_ai_spam_detection %}
Settings for AI-driven spam detection in user feedback.
{% enddocs %}

{% docs stg_sentry__project__is_member %}
Indicates if the user is a member of the project.
{% enddocs %}

{% docs stg_sentry__project__options_feedback_branding %}
Settings for branding in feedback forms for the project.
{% enddocs %}

{% docs stg_sentry__project__options_sentry_replay_rage_click_issues %}
Configuration for handling rage click issues in replays.
{% enddocs %}

{% docs stg_sentry__project__has_replay %}
Indicates if the project has replay functionality enabled.
{% enddocs %}

{% docs stg_sentry__project__symbolication_degraded %}
Indicates if the project has degraded symbolication services.
{% enddocs %}

{% docs stg_sentry__project__has_new_feedback %}
Indicates if the project has new user feedback available.
{% enddocs %}

{% docs stg_sentry__project__has_monitor %}
Indicates if the project has monitoring enabled.
{% enddocs %}

{% docs stg_sentry__project___fivetran_deleted %}
Indicates if the project record has been deleted by Fivetran.
{% enddocs %}

{% docs stg_sentry__project__options_quotas_spike_protection_disabled %}
Settings for disabling spike protection in quotas for the project.
{% enddocs %}

{% docs stg_sentry__project__data_scrubber %}
Indicates if custom data scrubbing rules are applied to the project.
{% enddocs %}

{% docs stg_sentry__project__has_custom_metric %}
Indicates if the project tracks custom metrics.
{% enddocs %}

{% docs stg_sentry__project___fivetran_synced %}
Indicates if the project record is synced by Fivetran.
{% enddocs %}

{% docs stg_sentry__project__first_event_at %}
Timestamp of the first event recorded for the project.
{% enddocs %}

{% docs stg_sentry__project__created_at %}
Timestamp of when the project was created.
{% enddocs %}

{% docs stg_sentry__project__project_latest_release %}
The most recent release associated with the project.
{% enddocs %}

{% docs stg_sentry__project__project_symbol_sources %}
Symbol sources configured for the project.
{% enddocs %}

{% docs stg_sentry__project__project_safe_field %}
List of fields marked as safe for the project.
{% enddocs %}

{% docs stg_sentry__project__project_sensitive_field %}
List of fields marked as sensitive for the project.
{% enddocs %}

