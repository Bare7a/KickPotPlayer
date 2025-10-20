/*
    Kick media parse
    Author: Bare7a - https://github.com/Bare7a
    Repository: https://github.com/KickPotPlayer/KickPotPlayer
*/

string GetTitle() {
    return "Kick";
}

string GetVersion() {
    return "1.2";
}

string GetDesc() {
    return "https://kick.com/";
}

bool PlayitemCheck(const string &in path) {
    return HostRegExpParse(path, "kick.com/" + getReg()) != "";
}

string PlayitemParse(const string &in path, dictionary &MetaData, array<dictionary> &QualityList) {
    if (HostRegExpParse(path, "/clips/" + getReg()).length() > 0) {
        return ParseClip(path, MetaData, QualityList);
    }

    if (HostRegExpParse(path, "/videos/" + getReg()).length() > 0) {
        return ParseVideo(path, MetaData, QualityList);
    }

    return ParseStream(path, MetaData, QualityList);
}

string ParseClip(const string &in path, dictionary &MetaData, array<dictionary> &QualityList) {
    string clipId = HostRegExpParse(path, "/clips/" + getReg());

    string apiUrl = "https://kick.com/api/v2/clips/" + clipId;
    string json = HostUrlGetString(apiUrl, "", "Content-Type: application/json");
    JsonValue channelData = ParseJsonFromRequest(json);

    if (!channelData.isObject() || !channelData["clip"].isObject()) {
        return "";
    }

    string game = channelData["clip"]["category"]["name"].asString();
    string title = channelData["clip"]["title"].asString();
    string author = channelData["clip"]["channel"]["username"].asString();
    string duration = parseInt(channelData["clip"]["duration"].asString()) * 1000;
    string thumbnail = channelData["clip"]["channel"]["profile_picture"].asString();
    string clippedBy = channelData["clip"]["creator"]["username"].asString();
    string playbackUrl = channelData["clip"]["clip_url"].asString();
    string viewerCount = channelData["clip"]["viewer_count"].asString();

    MetaData["title"] = author + " | " + title;
    MetaData["author"] = author;
    MetaData["content"] = game + " | " + "Clipped by " + clippedBy + " | "  + title;
    MetaData["viewCount"] = viewerCount;
    MetaData["webUrl"] = path;
    MetaData["duration"] = duration;
    MetaData["thumbnail"] = thumbnail;

    return playbackUrl;
}

string ParseVideo(const string &in path, dictionary &MetaData, array<dictionary> &QualityList) {
    string videoId = HostRegExpParse(path, "/videos/" + getReg());

    string apiUrl = "https://kick.com/api/v1/video/" + videoId;
    string json = HostUrlGetString(apiUrl, "", "Content-Type: application/json");
    JsonValue channelData = ParseJsonFromRequest(json);

    if (!channelData.isObject() || !channelData["livestream"].isObject()) {
        return "";
    }

    string game = channelData["livestream"]["categories"][0]["name"].asString();
    string title = channelData["livestream"]["session_title"].asString();
    string author = channelData["livestream"]["channel"]["user"]["username"].asString();
    string duration = parseInt(channelData["livestream"]["duration"].asString()) * 1000;
    string thumbnail = channelData["livestream"]["channel"]["user"]["profilepic"].asString();
    string viewerCount = channelData["views"].asString();
    string playbackUrl = channelData["source"].asString();

    MetaData["title"] = author + " | " + game;
    MetaData["author"] = author;
    MetaData["content"] = title;
    MetaData["viewCount"] = viewerCount;
    MetaData["webUrl"] = path;
    MetaData["duration"] = duration;
    MetaData["thumbnail"] = thumbnail;

    return playbackUrl;
}

string ParseStream(const string &in path, dictionary &MetaData, array<dictionary> &QualityList) {
    string username = HostRegExpParse(path, "kick.com/" + getReg());

    string apiUrl = "https://kick.com/api/v2/channels/" + username;
    string json = HostUrlGetString(apiUrl, "", "Content-Type: application/json");
    JsonValue channelData = ParseJsonFromRequest(json);

    if (!channelData.isObject() || !channelData["livestream"].isObject()) {
        return "";
    }

    string game = channelData["livestream"]["categories"][0]["name"].asString();
    string title = channelData["livestream"]["session_title"].asString();
    string author = channelData["user"]["username"].asString();
    string thumbnail = channelData["user"]["profile_pic"].asString();
    string playbackUrl = channelData["playback_url"].asString();
    string viewerCount = channelData["livestream"]["viewer_count"].asString();

    MetaData["title"] = author + " | " + game;
    MetaData["author"] = author;
    MetaData["content"] = title;
    MetaData["viewCount"] = viewerCount;
    MetaData["webUrl"] = path;
    MetaData["thumbnail"] = thumbnail;

    return playbackUrl;
}

JsonValue ParseJsonFromRequest(string json) {
    JsonReader jsonReader;
    JsonValue jsonRoot;
    
    if (jsonReader.parse(json, jsonRoot) && jsonRoot.isObject()) {
        return jsonRoot;
    }

    return JsonValue();
}

string getReg() {
    return "([-a-zA-Z0-9_]+)";
}
