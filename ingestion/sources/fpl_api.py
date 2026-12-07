import requests
import json
from datetime import datetime, timezone
import hashlib


from pathlib import Path

print(Path.cwd())


fpl_api_base = 'https://fantasy.premierleague.com/api'

endpoints = {
    'bootstrap-static':True,
    #'fixtures/':True,
    #'element-summary/{player_id}/':True,
    #'event/{event_id}/live/':False,
    #'entry/{manager_id}/':False,
    #'entry/{manager_id}/history/':False,
    'entry/{manager_id}/event/{event_id}/picks/':False,
    'leagues-classic/{league_id}/standings/':False,
    'leagues-h2h/{league_id}/standings/':False,
    'event-status/':True,
    #'dream-team/{event_id}/':False,
    #'team/set-piece-notes/':True,
    #'my-team/{manager_id}/':False,
    #'me/':False
}

from dataclasses import dataclass
@dataclass
class RequestResult:
    response: requests.Response
    fetch_started_at: datetime
    fetch_completed_at: datetime


def perform_api_request(url, timeout = 10):


    fetch_started_at = datetime.now(tz=timezone.utc)
    response = requests.get(url, timeout=timeout)
    fetch_completed_at = datetime.now(tz=timezone.utc)

    response.raise_for_status()

    result = RequestResult(
        response=response,
        fetch_started_at=fetch_started_at,
        fetch_completed_at=fetch_completed_at
    )

    return result



def build_file_metadata(api_result, file_name):

    response = api_result.response
    file_size_bytes=len(response.content)
    hash_object = hashlib.sha256(response.content)
    checksum = hash_object.hexdigest()

    metadata = {
        "file_name": file_name,
        "url": response.url,
        "status_code": response.status_code,
        "fetch_started_at": datetime.isoformat(api_result.fetch_started_at),
        "fetch_completed_at": datetime.isoformat(api_result.fetch_completed_at),
        "file_size_bytes": file_size_bytes,
        "checksum": checksum
    }
    
    return metadata



# 'chips', 'events', 'game_settings', 'game_config', 'phases', 'teams', 'total_players', 'element_stats', 'element_types', 'elements'

BASE_PATH = Path("C:\\Users\\User\\Documents\\Coding_projects\\FPL\\fpl_points_prediction")
DATA_PATH = BASE_PATH / 'data'

def prepare_file_path(source_name, batch_name, file_name):

    dir_path = DATA_PATH / 'tmp' / source_name / batch_name
    dir_path.mkdir(parents=True, exist_ok=True)
    file_path = dir_path / file_name

    return file_path
    

def write_json(dict_obj, file_path):

    with open(file_path, 'w') as f:
        json.dump(dict_obj, f, indent=4)


# TEMP metadata definers
def prepare_batch_manifest(batch_id, source_name):

    manifest = {
        "batch_id": batch_id,
        "source_name": source_name,
        "completed_at": None,
        "file_log": []
    }

    return manifest


# TEMP orchestrator
def orchestrator(source_name):

    # 0) Generate Batch_id (currently hard coding)
    batch_id = 4
    batch_name = f"batch_{batch_id}"

    # 1) Get batch manifest schema
    manifest_dict = prepare_batch_manifest(
        batch_id,
        source_name=source_name
    )
    
    # 2) Extract Data
    # Will be moved into a config file specifying the downloads in future
    files = [
        {"name": "bootstrap_static", "url": f"{fpl_api_base}/bootstrap-static"},
        {"name": "fixtures", "url": f"{fpl_api_base}/fixtures/"}
    ]

    # LOOP
    for file in files:

        # 2a) API Request
        api_result = perform_api_request(file['url'])

        # 2b) Parse API Request
        response_content = api_result.response.content
        file_metadata = build_file_metadata(
            api_result=api_result,
            file_name=file['name']
        )

        # checking it is valid json
        json.loads(response_content)

        # 2c) Save File Onto Disk
        file_path = prepare_file_path(
            source_name = source_name,
            batch_name = batch_name,
            file_name = f'{file['name']}.json'
        )

        with open(file_path, 'wb') as f:
            f.write(response_content)

        # 2d) Append File Metadata to Manifest
        manifest_dict['file_log'].append(file_metadata)

    # 3) Finalise manifest (add the complete time)
    completed_at = datetime.now(tz=timezone.utc)
    manifest_dict['completed_at'] = datetime.isoformat(completed_at)

    # 4) Output to disk
    manifest_path = prepare_file_path(
        source_name=source_name,
        batch_name=batch_name,
        file_name='manifest.json'
    )
    write_json(
        dict_obj=manifest_dict,
        file_path=manifest_path
    )

    # 5) Move To Raw Folder
    tmp_batch_datapath = DATA_PATH / 'tmp' / source_name / batch_name
    raw_batch_datapath = DATA_PATH / 'raw' / source_name / batch_name
    raw_batch_datapath.parent.mkdir(parents=True, exist_ok=True) # ensuring the directory exists
    tmp_batch_datapath.rename(raw_batch_datapath)


orchestrator(
    source_name = "fpl_api"
)