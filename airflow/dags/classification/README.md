## Data Classification Metadata Service

We maintain a metadata service at Deel to properly classify data objects within our data repo. Data is automatically classified on ingestion into the RAW layer.

The metadata service retrieves that classification, propagates it to downstream objects, and writes it back to the relevant Snowflake object.

In addition, this metadata service runs locally with SDF, as a wrapper of our DBT project, so that developers can see classifiers on their models, and add new classifiers in sdf.yml files.

### Metadata Service Flow

#### Pre-Compile Action - Executed via sdf/scripts bash script
1) In dbt/classification/ (if not exists) create a directory like database/schema/table.sdf.yml
2) Generate a .sdf.yml for every table in RAW db.
    - Do we generate from scratch every time? Probably easiest from a state management standpoint
    - We could also check if column exists before adding and check if classifier exists. this might get slow though
3) Populate each file with columns and classifiers

#### SDF Compile
- Runs natively to SDF engine, and propagates classifiers downstream in sdf.yml files

#### Post Compile Action
1) Read classifiers from sdftarget directory into a python data struct
2) We need to do a diff between current DB tag state and new / changed classifiers in SDF.
    - Need to think about best way to do this.
    - Maybe we have to fetch and store classification state from SNFL for all DB's, in the pre-compile step
3) Write new classifiers to Snowflake, alter existing classifiers in Snowflake, if they were changed in SDF



### Setup Steps
1) DBT Compile to generate full dbt artifacts
2) SDF DBT REFRESH to populate sdftarget
3) SDF COMPILE model_name
