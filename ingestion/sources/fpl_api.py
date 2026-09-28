import requests
import json
from datetime import datetime, timezone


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

def get_fpl_json(url):

    fetched_at = datetime.now(timezone.utc)
    r = requests.get(url, timeout=30)
    response_at = datetime.now(timezone.utc)

    r.raise_for_status()

    metadata = {
        "status_code":r.status_code,
        "reason":r.reason,
        "headers": r.headers,
        "request_started_at":fetched_at,
        "response_received_at":response_at,
        "url":r.url
    }
    
    return {
        "content": r.content,
        "metadata": metadata
    }





# 'chips', 'events', 'game_settings', 'game_config', 'phases', 'teams', 'total_players', 'element_stats', 'element_types', 'elements'

BASE_PATH = Path("C:\\Users\\User\\Documents\\Coding_projects\\FPL\\fpl_points_prediction")

def draft_json_writer(response_dict, filename):

    write_time = datetime.today().strftime("%Y-%m-%d_%H-%M-%S")
    dirpath = BASE_PATH / "data" / 'raw' / "fpi_api" / f'{write_time}_batch'
    dirpath.mkdir(parents=True, exist_ok=True)

    filepath = dirpath / filename

    with open(filepath, 'w') as f:
        json_string = json.dumps(
            response_dict['json_content'],
            indent=4
            )
        f.write(json_string)



# temp orchestrator
def orchestrator():

    # get bootstrap-static
    url = f'{fpl_api_base}/bootstrap-static'

    bootstrap = get_fpl_json(url)

    # parse to json
    bootstrap['json_content'] = json.loads(bootstrap['content'])

    draft_json_writer(bootstrap, 'bootstrap_static.json')



orchestrator()