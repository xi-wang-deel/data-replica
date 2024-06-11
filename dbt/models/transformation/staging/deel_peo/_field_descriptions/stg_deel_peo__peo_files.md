# stg_deel_peo__peo_files
{% docs stg_deel_peo__peo_files__peo_file_id %}
Table row identification value
{% enddocs %}

{% docs stg_deel_peo__peo_files__public_id %}
record public unique id
{% enddocs %}

{% docs stg_deel_peo__peo_files__deel_profile_id %}
Deel backend profile id to which this row will be related
{% enddocs %}

{% docs stg_deel_peo__peo_files__persisted_path_pattern %}
Path pattern to use to store/retrieve the file on the S3 service
{% enddocs %}

{% docs stg_deel_peo__peo_files__created_at %}
Date of the record creation
{% enddocs %}

{% docs stg_deel_peo__peo_files__updated_at %}
Date of the record last update
{% enddocs %}

{% docs stg_deel_peo__peo_files__filenames %}
Filenames to use - structure: Array<{ uid?: String, filename: String }>
{% enddocs %}