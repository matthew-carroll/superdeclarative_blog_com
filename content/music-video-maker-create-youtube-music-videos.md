---
title: Music Video Maker: Create YouTube Music Videos
date: December 20, 2026
excerpt: Quickly produce your YouTube vibe
description: How I designed Music Video Maker, a Mac desktop app for producing looping YouTube background music videos with drag-and-drop playlists, energy curves, and direct YouTube publishing.
image: /images/music-video-maker-hero.webp
socialImage: /images/music-video-maker-social.png
socialImageAlt: Music Video Maker: Create YouTube Music Videos — a Mac app with a vinyl turntable launch window, recent project cards, and an audio energy curve timeline.
---

Background music videos are popular on YouTube. They feature a looping video combined with a playlist of songs. I'm experimenting with creating these videos using AI generated songs. 

<div class="mvm-video-embed">
  <iframe
    src="https://www.youtube.com/embed/4Nt44OR2TYo"
    title="Christmas 1995 — Christmas Day background music video"
    loading="lazy"
    allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share"
    referrerpolicy="strict-origin-when-cross-origin"
    allowfullscreen>
  </iframe>
</div>

Background music videos are extremely simple. Loop a video with a series of songs for audio. But traditional video editing apps make it unnecessarily complicated and difficult.

![Adobe Premiere Pro timeline looping a single video clip over a playlist of songs](/images/music-video-maker-premiere.webp "Assembling a playlist video in Adobe Premiere Pro"){.wide}

I decided to build a Mac desktop app, specifically designed to produce these videos. It's called Music Video Maker, and this is how I designed it.

---

::: feature-left
![Music Video Maker launch window showing New Project, Open, and Recent Projects](/images/music-video-maker-hero.webp)

## Launch Window for Multiple Projects

This app will be used to create many videos over time. As a multi-project app, Music Video Maker starts with a dedicated launch screen. The user can start a new project, open an existing project from a file, or quickly open a recent project.
:::

::: feature-right
![Music Video Maker empty project window prompting for a looping video and song playlist](/images/music-video-maker-new-project.webp)

## New Project

We know what comprises a music video. It's a looping video, and a playlist of songs. The user is prompted for exactly those items in a new, empty project window.
:::

::: feature-left
![Music Video Maker song playlist with drag-and-drop handles, timestamps, and durations](/images/music-video-maker-playlist.webp)

## Easy Song Re-Ordering

One of the most annoying issues when assembling a music video in Premiere is re-ordering songs. A music video is basically a DJ set. Song order is critical. I want it to be as easy to re-arrange songs in a music video, as it is for a DJ to re-arrange songs in a set.

Music Video Maker assembles the video from a standard song playlist. Add whatever songs you want, then re-arrange them with drag and drop.
:::

::: feature-right
![Music Video Maker energy curve chart and song audio waveforms along the timeline](/images/music-video-maker-energy.webp)

## Design Your Energy

Related to song order is playlist energy. Some genres, like Techno, need to move crowd energy up and down throughout the set.

To help control crowd energy, Music Video Maker includes a chart of relative energy changes throughout the playlist. Higher BPM and louder music is higher, slower BPM and quieter music is lower.
:::

::: feature-left
![Music Video Maker Publish to YouTube sheet with thumbnail picker, title, disclosures, and auto-generated chapter timestamps](/images/music-video-maker-youtube-export.webp)

## Export to YouTube

The goal of Music Video Maker is to get music videos onto YouTube faster. It should be no surprise that it includes direct YouTube publishing.

Music Video Maker lets the user set the title, choose a thumbnail, add a description, and even auto-generates YouTube chapters for every song in the playlist.
:::

---

## In Production
I'm using Music Video Maker to produce videos for my LoFi Holiday Vibes channel. Check it out.

<a class="mvm-yt-channel-card" href="https://www.youtube.com/@LofiHolidayVibes" target="_blank" rel="noopener noreferrer">
  <div class="mvm-yt-banner">
    <img src="/images/lofi-holiday-vibes-banner.webp" alt="Lo-Fi Holiday Vibes YouTube channel banner" width="1360" height="225" loading="lazy" decoding="async" />
  </div>
  <div class="mvm-yt-body">
    <div class="mvm-yt-identity">
      <img class="mvm-yt-avatar" src="/images/lofi-holiday-vibes-avatar.webp" alt="Lofi Holiday Vibes channel avatar" width="160" height="160" loading="lazy" decoding="async" />
      <div class="mvm-yt-meta">
        <span class="mvm-yt-name">Lofi Holiday Vibes</span>
        <span class="mvm-yt-handle">@LofiHolidayVibes · YouTube</span>
      </div>
    </div>
    <span class="mvm-yt-cta">
      <svg width="18" height="13" viewBox="0 0 28 20" fill="none" aria-hidden="true">
        <rect width="28" height="20" rx="5" fill="#FF0033" />
        <path d="M11.5 6L18.5 10L11.5 14V6Z" fill="#FFFFFF" />
      </svg>
      <span>Visit Channel ↗</span>
    </span>
  </div>
</a>

## Like What You See?
If you like my approach to product design, [reach out](#contact) to see if I can help your team as a Product Manager, Product Designer, or Forward Deployed Engineer.
