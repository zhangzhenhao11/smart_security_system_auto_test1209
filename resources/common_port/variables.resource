*** Settings ***
Library           RequestsLibrary
Library           BuiltIn
Library           String
Variables         ../../config.yaml

*** Variables ***
${GLOBAL_WAIT}    13s
${AUDIO_WAIT}     8s
${base_url}       https://safety.zcwuli.com
