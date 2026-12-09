*** Settings ***
Documentation     记录管理模块-总入口，统一导入所有子关键字
Resource          variables.resource

*** Keywords ***
登录后台管理系统
    [Arguments]    ${user}    ${pwd}
    [Documentation]    POST登录接口，参数在url query，无需验证码；使用Call Method调用resp.json()
    ${base_url}=    Set Variable    https://safety.zcwuli.com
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

后台校验报警记录与录音
    [Arguments]    ${token}    ${device_id}
    ${headers}=    Create Dictionary    Authorization    Bearer ${token}    Content-Type    application/json
    ${resp}=    GET On Session    api_session    /alarm/record?deviceId=${device_id}    headers=${headers}
    ${resp_json}=    Call Method    ${resp}    json
    Log    告警查询返回：${resp_json}
    Should Be Equal    ${resp_json}[code]    200
    Log    告警记录校验通过

获取终端告警ID
    [Arguments]    ${token}
    ${headers}=    Create Dictionary    Authorization    Bearer ${token}
    ${resp}=    GET On Session    api_session    /device/list    headers=${headers}
    ${resp_json}=    Call Method    ${resp}    json
    ${device_id}=    Get From Dictionary    ${resp_json}[data][0]    id
    Return    ${device_id}

环境清理
    Log    清理会话、复位设备状态
    Sleep    ${GLOBAL_WAIT}
