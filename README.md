
# Video Player

Video Player is intended to be a replacement for QuickTime Player on macOS. It's
a simple video player with streamlined controls and a few handy editing
features.

This app is something of an experiment in vibe coding. I wanted to see how good
of an app I could develop in a language that I don't know well, relying on the
LLM to do most of the work. So far the results have been fairly impressive.
Claude has been able to generate some complex code very quickly. The main
drawback has been the readability and maintainablity of the code. I've had to
intervene and several different points in order to help keep things organized
and maintainable. Adding SwiftLint to enforce style and conventions has helped.

## Features

- Streamlined controls. I'm really not a fan of the playback controls in
  QuickTime, especially the giant-sized playhead on the playback timeline that
  is always in the way.
- A Movie Inspector window, just like QuickTime, only with a smaller subset of
  relevant info.
- It loops by default. Doesn't pretty much every video loop by default in the
  age of Tik-Tok? Now your player does too.
- Set the start/stop times for video playback. Nice if you want to create a meme
  or reaction video.
- A crop tool allows you to crop videos, including presets for vertical video
  sites.
- Non-desctructive editing. You changes are always saved as a new file rather
  than editing the existing one.

## Screenshots

<figure>
  <img src="docs/images/video-player-1.jpg" alt="The video player and inspector window">
  <figcaption align="center">
    <em>Using the Playback menu with Video Player. The Inspector window shows useful info about the video.</em>
  </figcaption>
</figure>

<br /><br />

<figure>
  <img src="docs/images/video-player-2.jpg" alt="Editing video">
  <figcaption align="center">
    <em>You can edit the video by cropping and setting the start/stop times then save the result.</em>
  </figcaption>
</figure>
