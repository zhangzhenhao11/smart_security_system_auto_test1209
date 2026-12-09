*** Settings ***
Documentation     防欺凌设备用例
Suite Setup       Create Session    api_session    ${base_url}    verify=False
Suite Teardown    Delete All Sessions
Resource          resources/common_port/variables.resource
Resource          resources/common_port/base_api_keywords.resource
Resource          resources/common_port/adb_audio_keywords.resource
Resource          resources/anti_bully_keywords.resource
Resource          resources/common_port_keywords.resource
Resource          resources/common_port/adb_phone_keywords.resource

*** Test Cases ***
TC001_无线防欺凌设备唤醒报警全流程-主联系人
    [Documentation]    全流程：设备在线校验-修改报警手机号与音量-播放唤醒音频-等待手机来电-接听-挂断-后台校验报警记录与录音
    [Setup]    登录后台管理系统    ${admin_user}    ${admin_pwd}
    校验设备在线状态    ${device_id}
    Comment    修改设备报警手机号和音量    ${device_id}    ${callPhoneOne}    ${callPhoneTwo}    ${callPhoneThree}    ${set_volume}
    异步播放音频    ${audio_path}
    sleep    2s
    Wait Until Keyword Succeeds    28s    200ms    判断手机来电    ${adb_serial}
    接听来电    ${adb_serial}
    sleep    5s
    挂断通话    ${adb_serial}
    sleep    180s
    ${gjid}    获取终端告警IDNEW    ${device_id}    ${answertime}
    后台校验报警记录与录音    ${gjid}    ${device_id}
    sleep    20s
    [Teardown]    环境清理

TC002_无线防欺凌设备唤醒报警全流程-次联系人-未接
    [Documentation]    全流程：设备在线校验-修改报警手机号与音量-播放唤醒音频-等待手机来电-接听-挂断-后台校验报警记录与录音
    [Setup]    登录后台管理系统    ${admin_user}    ${admin_pwd}
    校验设备在线状态    ${device_id}
    Comment    修改设备报警手机号和音量    ${device_id}    ${callPhoneOne}    ${callPhoneTwo}    ${callPhoneThree}    ${set_volume}
    同步播放音频    ${audio_path}
    sleep    35s
    Wait Until Keyword Succeeds    25    500ms    判断手机来电    ${adb_serial}
    sleep    2s
    接听来电    ${adb_serial}
    sleep    5s
    挂断通话    ${adb_serial}
    sleep    180s
    ${gjid}    获取终端告警IDNEW    ${device_id}    ${answertime}
    后台校验报警记录与录音    ${gjid}    ${device_id}
    [Teardown]    环境清理

TC003_无线防欺凌设备唤醒报警全流程-备用联系人-未接-未接
    [Documentation]    全流程：设备在线校验-修改报警手机号与音量-播放唤醒音频-等待手机来电-接听-挂断-后台校验报警记录与录音
    [Setup]    登录后台管理系统    ${admin_user}    ${admin_pwd}
    校验设备在线状态    ${device_id}
    Comment    修改设备报警手机号和音量    ${device_id}    ${callPhoneOne}    ${callPhoneTwo}    ${callPhoneThree}    ${set_volume}
    同步播放音频    ${audio_path}
    sleep    70s
    Wait Until Keyword Succeeds    25    500ms    判断手机来电    ${adb_serial}
    sleep    2s
    接听来电    ${adb_serial}
    sleep    5s
    挂断通话    ${adb_serial}
    sleep    180s
    ${gjid}    获取终端告警IDNEW    ${device_id}    ${answertime}
    后台校验报警记录与录音    ${gjid}    ${device_id}
    sleep    20s
    [Teardown]    环境清理

test
    [Setup]    登录后台管理系统    ${admin_user}    ${admin_pwd}
    Comment    异步播放音频    ${audio_path}
    Comment    sleep    2s
    Comment    Wait Until Keyword Succeeds    22s    500ms    判断手机来电
    Comment    接听来电
    Comment    sleep    3s
    Comment    挂断通话
    ${pending_id}    查询待处理报警并获取pending_id    20261124150521    619AB7DF
    Comment    删除待处理报警
    [Teardown]    环境清理

指针控制手机接听挂断来电
    ADB Swipe    531    1686    496    2005
    sleep    10s
    ADB Tap At    525    2098

TC001_无线防欺凌设备唤醒报警全流程-次联系人-主动挂断
    [Documentation]    全流程：设备在线校验-修改报警手机号与音量-播放唤醒音频-等待手机来电-接听-挂断-后台校验报警记录与录音
    [Setup]    登录后台管理系统    ${admin_user}    ${admin_pwd}
    校验设备在线状态    ${device_id}
    Comment    修改设备报警手机号和音量    ${device_id}    ${callPhoneOne}    ${callPhoneTwo}    ${callPhoneThree}    ${set_volume}
    同步播放音频    ${audio_path}
    Wait Until Keyword Succeeds    24    2s    判断手机来电    ${adb_serial}
    sleep    2s
    挂断通话    ${adb_serial}
    sleep    20s
    Wait Until Keyword Succeeds    30    500ms    判断手机来电    ${adb_serial}
    sleep    2s
    接听来电    ${adb_serial}
    sleep    5s
    Comment    检查通话状态为通话中    ${adb_serial}
    挂断通话    ${adb_serial}
    Comment    判断通话空闲    ${adb_serial}
    Comment    sleep    180s
    Comment    ${gjid}    获取终端告警IDNEW    ${device_id}    ${answertime}
    Comment    后台校验报警记录与录音    ${gjid}    ${device_id}
    sleep    20s
    [Teardown]    环境清理

指针控制微信视频接听
    Comment    ADB Tap At    937    321
    ADB Tap At    429    285
    sleep    3s
    ADB Tap At    784    1852
    sleep    10s
    ADB Tap At    534    1850

TC001_无线防欺凌设备唤醒报警全流程-备用联系人
    [Documentation]    全流程：设备在线校验-修改报警手机号与音量-播放唤醒音频-等待手机来电-接听-挂断-后台校验报警记录与录音
    [Setup]    登录后台管理系统    ${admin_user}    ${admin_pwd}
    校验设备在线状态    ${device_id}
    Comment    修改设备报警手机号和音量    ${device_id}    ${callPhoneOne}    ${callPhoneTwo}    ${callPhoneThree}    ${set_volume}
    同步播放音频    ${audio_path}
    sleep    2s
    Wait Until Keyword Succeeds    28    500ms    判断手机来电    ${adb_serial}
    sleep    2s
    挂断通话    ${adb_serial}
    sleep    20s
    Wait Until Keyword Succeeds    28    500ms    判断手机来电    ${adb_serial}
    sleep    2s
    挂断通话    ${adb_serial}
    sleep    20s
    Wait Until Keyword Succeeds    28    500ms    判断手机来电    ${adb_serial}
    sleep    2s
    接听来电    ${adb_serial}
    sleep    5s
    Comment    检查通话状态为通话中    ${adb_serial}
    挂断通话    ${adb_serial}
    Comment    sleep    180s
    Comment    ${gjid}    获取终端告警IDNEW    ${device_id}    ${answertime}
    Comment    后台校验报警记录与录音    ${gjid}    ${device_id}
    [Teardown]    环境清理

TC001_test
    [Documentation]    全流程：设备在线校验-修改报警手机号与音量-播放唤醒音频-等待手机来电-接听-挂断-后台校验报警记录与录音
    Comment    异步播放音频    ${audio_path}
    Comment    sleep    2s
    Wait Until Keyword Succeeds    18    200ms    判断手机来电    ${adb_serial}
    Comment    ADB Swipe    511    1653    518    2004
    Comment    sleep    3s
    Comment    ADB Tap At    497    2080
    接听来电
    sleep    3s
    检查通话状态为通话中    ${adb_serial}
    挂断通话
    判断通话空闲    ${adb_serial}
