*** Settings ***
Documentation     底层通用接口（登录、通用请求、登出）
Resource          variables.resource

*** Keywords ***
登录后台管理系统
    [Arguments]    ${user}    ${pwd}
    [Documentation]    POST登录接口，参数在url query，无需验证码；使用Call Method调用resp.json()
    RequestsLibrary.Create Session    backend    ${base_url}    verify=${False}
    ${params}=    Create Dictionary    username=${user}    password=${pwd}
    ${resp}=    RequestsLibrary.POST On Session    backend    /safety/login    params=${params}
    Log    响应状态码：${resp.status_code}
    Log    响应原文：${resp.text}
    Run Keyword If    ${resp.status_code} != 200    Fail    登录请求失败，状态码：${resp.status_code}
    # ✅ 核心正确写法：Call Method
    ${resp_json}=    Call Method    ${resp}    json
    Log    登录返回完整JSON: ${resp_json}
    ${bearer_token}=    Collections.Get From Dictionary    ${resp_json}    token
    Log    获取到Bearer Token：${bearer_token}
    Set Suite Variable    ${backend_token}    ${bearer_token}
    [Return]    ${backend_token}

环境清理
    Log    清理会话、复位设备状态
    Sleep    ${GLOBAL_WAIT}

播放唤醒音频
    [Arguments]    ${audio_file}
    Evaluate    __import__("subprocess").Popen([r"D:/zdhsoftware/ffmpeg-9.0.2-full_build/bin/ffplay.exe", "-autoexit", "-nodisp", r"${audio_file}"])
    Sleep    ${AUDIO_WAIT}
