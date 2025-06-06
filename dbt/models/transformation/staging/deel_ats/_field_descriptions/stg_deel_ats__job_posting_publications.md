# stg_deel_ats__job_posting_publications

{% docs stg_deel_ats__job_posting_publications__job_posting_publications_id %}
Primary key
{% enddocs %}

{% docs stg_deel_ats__job_posting_publications__job_location_id %}
Reference to Job Location
{% enddocs %}

{% docs stg_deel_ats__job_posting_publications__organization_id %}
Foreign key to organizations table
{% enddocs %}

{% docs stg_deel_ats__job_posting_publications__job_board_id %}
Foreign key to job_boards table
{% enddocs %}

{% docs stg_deel_ats__job_posting_publications__current_state_id %}
Foreign key to job_posting_publication_states table
{% enddocs %}

{% docs stg_deel_ats__job_posting_publications__applicable_external_job_board_id %}
Reference to External Job Board that will receive the job applications
{% enddocs %}

{% docs stg_deel_ats__job_posting_publications__updated_by_hris_organization_user_id %}
HOU ID of the user who last updated this record
{% enddocs %}

{% docs stg_deel_ats__job_posting_publications__job_employment_type_id %}
Reference to Job Employment Type
{% enddocs %}

{% docs stg_deel_ats__job_posting_publications__external_reference_id %}
External reference ID for the job posting publication
{% enddocs %}

{% docs stg_deel_ats__job_posting_publications__job_posting_id %}
Foreign key to job_postings table
{% enddocs %}

{% docs stg_deel_ats__job_posting_publications__created_by_hris_organization_user_id %}
ID of the user who created this record
{% enddocs %}

{% docs stg_deel_ats__job_posting_publications__experience_level_slug %}
Experience level of job posting publication
{% enddocs %}

{% docs stg_deel_ats__job_posting_publications__external_url %}
External URL for the job posting on the job board
{% enddocs %}

{% docs stg_deel_ats__job_posting_publications__workplace_location_enum %}
Workplace location of job posting publication
{% enddocs %}

{% docs stg_deel_ats__job_posting_publications__created_at %}
Creation timestamp
{% enddocs %}

{% docs stg_deel_ats__job_posting_publications__expires_at %}
Timestamp at which the job posting publication expires on the job board
{% enddocs %}

{% docs stg_deel_ats__job_posting_publications__updated_at %}
Last update timestamp
{% enddocs %}

{% docs stg_deel_ats__job_posting_publications__category_slugs %}
Job posting publication categories
{% enddocs %}
