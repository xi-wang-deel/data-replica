# stg_deel_ats__job_boards

{% docs stg_deel_ats__job_boards__job_board_id %}
Primary key
{% enddocs %}

{% docs stg_deel_ats__job_boards__updated_by_hris_organization_user_id %}
HrisOrganizationUser who last updated the job board
{% enddocs %}

{% docs stg_deel_ats__job_boards__created_by_hris_organization_user_id %}
HrisOrganizationUser who created the job board
{% enddocs %}

{% docs stg_deel_ats__job_boards__organization_id %}
Foreign key to organizations table
{% enddocs %}

{% docs stg_deel_ats__job_boards__career_page_setting_id %}
Optional foreign key to career page settings in case of internal/external career pages
{% enddocs %}

{% docs stg_deel_ats__job_boards__status_enum %}
Status of job board
{% enddocs %}

{% docs stg_deel_ats__job_boards__type_enum %}
Type of job board
{% enddocs %}

{% docs stg_deel_ats__job_boards__updated_at %}
Last update timestamp
{% enddocs %}

{% docs stg_deel_ats__job_boards__created_at %}
Creation timestamp
{% enddocs %}

{% docs stg_deel_ats__job_boards__settings_json %}
Job board settings
{% enddocs %}
