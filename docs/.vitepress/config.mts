import { defineConfig } from "vitepress"

export default defineConfig({
	lang: "en-US",
	title: "FlintUI",
	description: "Liquid glass UI library for Roblox script hubs with Footagesus Icons and an optional key system",
	base: "/FlintUI/",
	cleanUrls: true,
	lastUpdated: true,
	head: [["meta", { name: "theme-color", content: "#0a84ff" }]],
	themeConfig: {
		logo: "/logo.svg",
		nav: [
			{ text: "Guide", link: "/guide/getting-started", activeMatch: "/guide/" },
			{ text: "Elements", link: "/elements/overview", activeMatch: "/elements/" },
			{ text: "Examples", link: "/examples" },
			{
				text: "v1.1.1",
				items: [
					{ text: "Changelog", link: "/changelog" },
					{ text: "GitHub", link: "https://github.com/watereater5558-bytecode/FlintUI" },
				],
			},
		],
		sidebar: {
			"/guide/": [
				{
					text: "Introduction",
					items: [
						{ text: "Getting Started", link: "/guide/getting-started" },
						{ text: "Window", link: "/guide/window" },
						{ text: "Profile Panel", link: "/guide/profile-panel" },
						{ text: "Key System", link: "/guide/key-system" },
					],
				},
				{
					text: "Customization",
					items: [
						{ text: "Themes and Accents", link: "/guide/themes" },
						{ text: "Icons", link: "/guide/icons" },
						{ text: "Config and Flags", link: "/guide/config" },
					],
				},
			],
			"/elements/": [
				{
					text: "Elements",
					items: [
						{ text: "Overview", link: "/elements/overview" },
						{ text: "Controls", link: "/elements/controls" },
						{ text: "Display", link: "/elements/display" },
						{ text: "Layout", link: "/elements/layout" },
					],
				},
			],
			"/": [
				{
					text: "Guide",
					items: [
						{ text: "Getting Started", link: "/guide/getting-started" },
						{ text: "Window", link: "/guide/window" },
						{ text: "Profile Panel", link: "/guide/profile-panel" },
						{ text: "Key System", link: "/guide/key-system" },
						{ text: "Themes and Accents", link: "/guide/themes" },
						{ text: "Icons", link: "/guide/icons" },
						{ text: "Config and Flags", link: "/guide/config" },
					],
				},
				{
					text: "Elements",
					items: [
						{ text: "Overview", link: "/elements/overview" },
						{ text: "Controls", link: "/elements/controls" },
						{ text: "Display", link: "/elements/display" },
						{ text: "Layout", link: "/elements/layout" },
					],
				},
				{
					text: "More",
					items: [
						{ text: "Examples", link: "/examples" },
						{ text: "Changelog", link: "/changelog" },
					],
				},
			],
		},
		socialLinks: [{ icon: "github", link: "https://github.com/watereater5558-bytecode/FlintUI" }],
		search: { provider: "local" },
		footer: {
			message: "Released under the MIT License.",
			copyright: "Copyright 2026 FlintUI Contributors",
		},
		docFooter: { prev: "Previous page", next: "Next page" },
		outline: { level: [2, 3], label: "On this page" },
	},
})
