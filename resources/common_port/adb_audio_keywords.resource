*** Settings ***
Documentation     手机硬件自动化-判断手机来电、接听来电、挂断电话等
Resource          variables.resource
Library           DateTime

*** Keywords ***
判断手机来电
    [Arguments]    ${adb_serial}
    [Documentation]    mRingingCallState=5：来电振铃
    Log To Console    adb_serial = ${adb_serial}
    ${cmd}=    Set Variable    ${ADB} -s ${adb_serial} shell dumpsys telephony.registry
    ${ret}=    Run Process    ${cmd}    shell=True    stdout=True    stderr=True
    ${std}=    Set Variable    ${ret.stdout}
    Log To Console    ${std}
    # 判断输出里包含 mRingingCallState=5
    Should Contain    ${std}    mRingingCallState=5

接听来电
    [Arguments]    ${adb_serial}
    Log To Console    开始循环尝试接听，设备：${adb_serial}
    Wait Until Keyword Succeeds    18s    2s    内部单次接听并校验通话    ${adb_serial}
    Log To Console    ✅ 接听流程完成

内部单次接听并校验通话
    [Arguments]    ${adb_serial}
    Run Process    adb    -s    ${adb_serial}    shell    input    keyevent    5
    Sleep    0.8s
    检查通话状态为通话中    ${adb_serial}
    ${answertime}=    Get Time
    Set Suite Variable    ${answertime}
    Log To Console    ✅ 接听成功，接听时间=${answertime}

检查通话状态为通话中
    [Arguments]    ${adb_serial}
    [Documentation]    mCallState=2：CALL_STATE_OFFHOOK，**摘机 / 通话中**
    ...    mRingingCallState=0：不再振铃
    ...    mForegroundCallState=1：前台通话激活（就是正在通话）
    ...    mBackgroundCallState=0：没有保持的后台通话
    ${cmd}=    Set Variable    ${ADB} -s ${adb_serial} shell dumpsys telephony.registry
    ${ret}=    Run Process    ${cmd}    shell=True    stdout=True    stderr=True
    ${std}=    Set Variable    ${ret.stdout}
    Log To Console    当前电话状态：${std}
    Should Contain    ${std}    mCallState=2
    Should Contain    ${std}    mForegroundCallState=1

挂断通话
    [Arguments]    ${adb_serial}
    Log To Console    执行挂断，设备序列号=${adb_serial}
    ${ret}=    Run Process    D:/zdhsoftware/platform-tools/adb.exe    -s    ${adb_serial}    shell    input    keyevent    6
    Log To Console    挂断命令返回: ${ret.stdout}
    # 等待直到状态变为空闲，确认挂断生效
    Wait Until Keyword Succeeds    10s    500ms    判断通话空闲    ${adb_serial}
    # ✅ 挂断成功后再抓取挂断时间（时序正确）
    ${hangup_epoch}=    Get Current Date    result_format=epoch
    ${hangup_datetime}=    Get Current Date    result_format=%Y-%m-%d %H:%M:%S
    Set Suite Variable    ${hangup_epoch}
    Set Suite Variable    ${hangup_datetime}
    Log To Console    ✅ 挂断触发时间(本地): ${hangup_datetime} , epoch=${hangup_epoch}

判断通话空闲
    [Arguments]    ${adb_serial}
    [Documentation]    mCallState=0：**CALL_STATE_IDLE 空闲**（无任何通话）
    ...    mRingingCallState=0：**没有振铃、没有来电**（你之前抓到的来电是 `mRingingCallState=5`）
    ...    mForegroundCallState=0：前台无通话
    ...    mBackgroundCallState=0：后台无保持通话
    ${cmd}=    Set Variable    ${ADB} -s ${adb_serial} shell dumpsys telephony.registry
    ${ret}=    Run Process    ${cmd}    shell=True    stdout=True    stderr=True
    ${std}=    Set Variable    ${ret.stdout}
    Log To Console    当前电话状态：${std}
    Should Contain    ${std}    mRingingCallState=0
    Should Contain    ${std}    mForegroundCallState=0

接听来电1
    Log To Console    执行接听，设备序列号=${adb_serial}
    ${ret}=    Run Process    D:/zdhsoftware/platform-tools/adb.exe    -s    ${adb_serial}    shell    input    keyevent    5
    ${answertime}    get time
    Set Suite Variable    ${answertime}
    Log To Console    接听命令返回：${ret.stdout}
    Sleep    10s

挂断通话1
    [Arguments]    ${adb_serial}
    Log To Console    执行挂断，设备序列号=${adb_serial}
    ${ret}=    Run Process    D:/zdhsoftware/platform-tools/adb.exe    -s    ${adb_serial}    shell    input    keyevent    6
    Log To Console    挂断命令返回: ${ret.stdout}
    # 等待直到状态变为空闲，确认挂断生效
    Wait Until Keyword Succeeds    10s    500ms    判断通话空闲    ${adb_serial}
    # ✅ 挂断成功后再抓取挂断时间（时序正确）
    ${hangup_epoch}=    Get Current Date    result_format=epoch
    ${hangup_datetime}=    Get Current Date    result_format=%Y-%m-%d %H:%M:%S
    Set Suite Variable    ${hangup_epoch}
    Set Suite Variable    ${hangup_datetime}
    Log To Console    ✅ 挂断触发时间(本地): ${hangup_datetime} , epoch=${hangup_epoch}
