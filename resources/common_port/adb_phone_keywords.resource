*** Settings ***
Documentation     手机指针操作
Resource          variables.resource
Library           Process
Library           Collections

*** Variables ***
${ADB_PREFIX}     adb

*** Keywords ***
ADB Tap At
    [Arguments]    ${x}    ${y}
    [Documentation]    点击坐标
    ${cmd}=    Create List    ${ADB_PREFIX}    shell    input    tap    ${x}    ${y}
    Run Process    @{cmd}    stdout=subprocess.DEVNULL    stderr=subprocess.DEVNULL

ADB Swipe
    [Arguments]    ${x1}    ${y1}    ${x2}    ${y2}    ${duration}=300
    [Documentation]    滑动坐标
    ${cmd}=    Create List    ${ADB_PREFIX}    shell    input    swipe    ${x1}    ${y1}    ${x2}    ${y2}    ${duration}
    Run Process    @{cmd}    stdout=subprocess.DEVNULL    stderr=subprocess.DEVNULL

ADB Long Tap
    [Arguments]    ${x}    ${y}    ${hold_ms}=2000
    [Documentation]    长按坐标
    ${cmd}=    Create List    ${ADB_PREFIX}    shell    input    swipe    ${x}    ${y}    ${x}    ${y}    ${hold_ms}
    Run Process    @{cmd}    stdout=subprocess.DEVNULL    stderr=subprocess.DEVNULL

ADB Drag Start
    [Arguments]    ${x}    ${y}
    [Documentation]    分段拖拽
    Run Process    ${ADB_PREFIX} shell input motionevent DOWN ${x} ${y}

ADB Drag Move
    [Arguments]    ${x}    ${y}
    Run Process    ${ADB_PREFIX} shell input motionevent MOVE ${x} ${y}

ADB Drag End
    [Arguments]    ${x}    ${y}
    Run Process    ${ADB_PREFIX} shell input motionevent UP ${x} ${y}

ADB Get Screen Size
    [Documentation]    获取屏幕分辨率
    ${ret}=    Run Process    ${ADB_PREFIX} shell wm size
    ${stdout}=    ${ret.stdout}
    ${size}=    Get Regexp Matches    ${stdout}    (\\d+)x(\\d+)
    [Return]    ${size[0]}    ${size[1]}
