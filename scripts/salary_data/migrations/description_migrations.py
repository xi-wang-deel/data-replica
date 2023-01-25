import pandas as pd
import re
from sklearn.feature_extraction.text import TfidfVectorizer
from nltk.corpus import stopwords
from scipy.sparse import vstack
from sklearn.metrics.pairwise import cosine_similarity
import multiprocessing

# Import
print("Loading data...")
data = pd.read_csv("contract.csv")
job_titles = pd.read_csv("JobTitles.csv")
seniority = pd.read_csv("Seniority.csv")

# Initial data
print("Initial data manipulation...")
data.fillna("", inplace=True)
data["fuzzy_name"] = data["name"].apply(lambda x: re.sub("[^a-zA-Z0-9]", "", x.lower()))
data["fuzzy_description"] = data["description"].apply(
    lambda x: re.sub("[^a-zA-Z0-9]", "", x.lower())
)

job_titles["fuzzy_name"] = job_titles["name"].apply(
    lambda x: re.sub("[^a-zA-Z0-9]", "", x.lower())
)

seniority["fuzzy_name"] = seniority["name"].apply(
    lambda x: re.sub("[^a-zA-Z0-9]", "", x.lower())
)

# Fuzzy match
print("Initial data fuzzy match...")
roles = job_titles["fuzzy_name"].tolist() + [
    "salesmanager",
    "itengineer",
    "contentmanager",
    "seniortalentacquisitionpartner",
    "technicallead",
    "youtubevideo",
    "talentacquisition",
    "scientist",
    "salesengineer",
    "graphicaldesign",
]
seniority = [
    "clevel",
    "vicepresident",
    "seniorvicepresident",
    "vp",
    "svp",
    "director",
    "head",
    "lead",
    "senior",
    "mid",
    "junior",
    "principal",
    "chief",
]

data["name_match"] = data["fuzzy_name"].apply(lambda x: [i for i in roles if i in x])
data["description_match"] = data["fuzzy_description"].apply(
    lambda x: [i for i in roles if i in x]
)
data["name_seniority"] = data["name"].apply(lambda x: [i for i in seniority if i in x])
data["description_seniority"] = data["description"].apply(
    lambda x: [i for i in seniority if i in x]
)

data["name_match_40"] = data["fuzzy_name"].apply(
    lambda x: [i for i in roles if i in x[:40]]
)
data["description_match_40"] = data["fuzzy_description"].apply(
    lambda x: [i for i in roles if i in x[:40]]
)
data["seniority_match_40"] = data["fuzzy_description"].apply(
    lambda x: [i for i in seniority if i in x[:40]]
)

data["roles"] = data["name_match"] + data["description_match"]
data["levels"] = data["name_seniority"] + data["description_seniority"]

df = data[
    [
        "id",
        "name",
        "description",
        "roles",
        "levels",
        "name_match_40",
        "description_match_40",
        "name_seniority",
        "seniority_match_40",
    ]
].copy()
df["role_match"] = (
    df["name_match_40"]
    .apply(lambda x: max(x, key=len) if len(x) > 0 else None)
    .combine_first(
        df["description_match_40"].apply(
            lambda x: max(x, key=len) if len(x) > 0 else ""
        )
    )
)

# TF-IDF
print("TF-IDF Matrix...")
vectorizer = TfidfVectorizer(
    analyzer="word",
    ngram_range=(1, 2),
    min_df=0.003,
    max_df=0.5,
    max_features=5000,
    stop_words=stopwords.words("english"),
)  # might need to download stopwords, follow prompt

tfidf_matrix = vectorizer.fit_transform(df["description"])
tfidf_feature_names = vectorizer.get_feature_names()


# Track profiles
def get_track_profile(tracks, track_id, tfidf_matrix):
    idx = tracks["id"].tolist().index(track_id)
    track_profile = tfidf_matrix[idx : idx + 1]
    return track_profile


def get_track_profiles(tracks, track_ids, tfidf_matrix):
    track_profiles_list = [
        get_track_profile(tracks, x, tfidf_matrix) for x in track_ids
    ]
    track_profiles = vstack(track_profiles_list)
    return track_profiles


print("Create profiles...")
track_profiles = get_track_profiles(df, df["id"], tfidf_matrix)

# TFIDF for similar to existing descriptions


class ContentRecommender:
    def __init__(self, tracks, track_profiles, tfidf_matrix):
        self.tracks = tracks
        self.tfidf_matrix = tfidf_matrix
        self.track_profiles = track_profiles
        self.model_name = "Content-based Recommender"

    def _get_similar_tracks(self, playlist_id):
        # Computes the cosine similarity between the playlist profile and all profiles
        cosine_similarities = cosine_similarity(
            self.track_profiles[playlist_id], self.tfidf_matrix
        )
        similar_indices = cosine_similarities.argsort().flatten()
        # Sort the similar tracks by similarity
        similar_tracks = sorted(
            [
                (self.tracks["id"].tolist()[i], cosine_similarities[0, i])
                for i in similar_indices
            ],
            key=lambda x: -x[1],
        )
        return similar_tracks

    def recommend_tracks(self, playlist_id, ignore_ids=[]):
        similar_tracks = self._get_similar_tracks(playlist_id)
        similar_tracks_non_interacted = list(
            filter(lambda x: x[0] not in ignore_ids, similar_tracks)
        )
        recommendations_df = (
            pd.DataFrame(similar_tracks_non_interacted, columns=["id", "recStrength"])
            .drop_duplicates(subset="id", keep="first")
            .reset_index()
            .sort_values("recStrength", ascending=False)
        )

        return recommendations_df


print("Create content model...")
content_model = ContentRecommender(df, track_profiles, tfidf_matrix)

# Main code

print("Running language model...")

try:
    indexes = df[df["role_match"] == ""].index.tolist()
    ignore_ids = df[df["role_match"] == ""]["id"].tolist()
    print(f"Descriptions to process: {len(indexes)}")

    def process(i):
        print(i, df.iloc[i]["id"])
        temp_data = content_model.recommend_tracks(i, ignore_ids)
        temp_data = temp_data[temp_data["recStrength"] >= 0.3]
        temp_data.to_pickle(f"tfidf_data/{df.iloc[i]['id']}.pkl")

    p = multiprocessing.Pool()
    p.map_async(process, indexes)

    p.close()
    p.join()  # Wait for all child processes to close.

except Exception as e:
    print(e)
