# <img src="src/Assets/Icons/Studio.png" alt="Studio logo" height="64px"> StudioDream

[![Discord][discord_img]][discord]
[![Latest ][latest_img ]][latest ]

StudioDream is an engine that is intended to take the accessibility of ROBLOX, along with the awesome features engines such as Godot provide (Like Resources), and package them together

[discord]:     https://discord.gg/aaw7TesFxN
[discord_img]: https://img.shields.io/badge/discord-server-blue?logo=discord
[latest_img]:  https://img.shields.io/badge/release-latest-blue?logo=github
[latest]:      https://github.com/StudioDreamEngine/StudioDream/releases/latest

![image](https://github.com/StudioDreamEngine/StudioDream/blob/main/src/Assets/Thumbnails/Latest.png)

# NOTICE
Despite StudioDream being under the EPL-2.0 License, We are strongly against the usage of AI or LLMs in any way, shape or form either contributing to this project, or being trained off of this project.

Any pull requests where LLMs have been used will be immediately closed.

# Overview
The documentation repo is located [here](https://github.com/StudioDreamEngine/StudioDream-Docs), hosted on our website [here](https://docs.studiodream.dev/)!

StudioDream currently uses the [3DreamEngine](https://github.com/3dreamengine/3DreamEngine) project, however it is a highly edited version of it tailored to our needs

# Running/Development
**StudioDream requires LÖVE 12 to run, get it from the [GitHub actions artifacts](https://github.com/love2d/love/actions) from the official LÖVE GitHub repository (requires an account)**

## Windows
To run the StudioDream app, open the ``src`` folder in Command Prompt and run ``lovec .``

## Linux
**Make sure the LÖVE 12 AppImage is within a folder located at ``love/love12.AppImage`` in the repository**

Use ``test-love12.sh`` to run StudioDream

# Building a Release
Building should be pretty simple on both platforms.

Simply just run the corresponding batch or bash files in the ``build`` directory
(``linux.sh`` for Linux, ``win.bat`` for Windows)

# Contributing
TODO
