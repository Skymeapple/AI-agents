# World cinema influence network: summary

This is a short version of `World cinema influence network.md`. It gives the main findings, the size and shape of the network, and the limits of the evidence.

**Evidence limit.** Every sourced claim comes from English Wikipedia articles fetched on 26 December 2026, often read only in part. No scholarly book, journal, database or archive was opened. Claims that came only from the researchers' background knowledge are marked unverified. Treat everything here as leads to check against the literature.

## The comparative picture

**Three production modes recur in every region.**

- A commercial studio, star and genre industry built on local music and theatre: Hollywood, Bombay, Cairo, Istanbul's Yeşilçam, Mexico City, Japan's majors, Hong Kong's Shaw Brothers.
- A realist or art cinema with a non-market patron, defined against the first mode: the French New Wave, New German Cinema, Cinema Novo, Satyajit Ray, Iranian art cinema.
- Cinema installed from outside by colonial or state institutions: British colonial film units, Soviet republic studios, Japanese colonial studios, French rule in West Africa.

Video later opened a fourth route outside all three, with Ghanaian features from 1986 and Nigeria's *Living in Bondage* in 1992.

**Two style poles recur, with a third line from the 1960s.**

- Formalist and kinetic: Méliès, Expressionism, Soviet montage, giallo, chanbara, wuxia, heroic bloodshed, anime.
- Realist and location-based: Lumière, poetic realism, neorealism, Free Cinema, the new waves, Dogme 95, the Romanian New Wave.
- Long-take modernism: Antonioni, Jancsó and Tarkovsky through Tarr, Hou Hsiao-hsien, Tsai Ming-liang, Kiarostami and Lav Diaz. Critics later grouped this as "slow cinema".

**One sequence repeats.** A weakened studio or state system lets in a young cohort trained outside it, and festivals supply the audience: Japan around 1960, Hong Kong 1979, Taiwan 1982, mainland China 1984, Korea and Thailand in the late 1990s. This pattern is the researchers' inference from the cases they read.

**Each period had a dominant channel of transmission.**

| Period | Dominant channel | Anchor in the sources |
|---|---|---|
| 1895–1914 | French equipment and distribution | Pathé held almost half the world market |
| 1918–1939 | Hollywood exports; hiring of European talent | About 70% of world screen time by 1937 |
| 1927–1934 | Sound and language barriers | 164 of 172 Indian features were talkies by 1934 |
| 1933–1950 | Political exile and wartime relocation | Shanghai émigrés shift Chinese-language cinema to Hong Kong |
| 1945–1965 | Festivals, film societies, state schools | *Rashomon* wins the Golden Lion at Venice, 1951 |
| 1958–1975 | Lightweight sync sound; manifestos | Rouch credits Canada for cinéma vérité |
| 1970s–1990s | Dubbed distribution, home video, VCD | 8 million VCD players reported sold in China in 1997 |
| 1990s–2000s | Personnel hiring; remake rights; festival funds | *Infernal Affairs* remake rights sold for US$1.75 million |
| 2010s–2020s | Streaming platforms and dubbing | *Squid Game*: over 111 million viewers in 28 days |

## The network

The merged graph (`research_notes/World cinema influence network/network.json`) holds 289 nodes and 442 directed links. Each link has a type, a period, evidence text, a confidence grade and a source.

| Link type | Links |
|---|---|
| Stylistic influence | 198 |
| Institutional | 77 |
| Personnel migration | 63 |
| Training | 50 |
| Remake or adaptation | 29 |
| Reaction against | 25 |

Of the 442 links, 291 are graded high confidence, 125 medium and 26 low. 41 are marked unverified.

**Most connected nodes** (links in the merged graph; counts depend on how nodes were merged and on Wikipedia's coverage):

| Node | Links | In | Out |
|---|---|---|---|
| Classical Hollywood | 42 | 8 | 34 |
| Italian Neorealism | 23 | 4 | 19 |
| French New Wave | 23 | 7 | 16 |
| New Hollywood | 18 | 11 | 7 |
| Soviet montage | 18 | 3 | 15 |
| Masala film / Bollywood | 16 | 11 | 5 |
| Japanese studio golden ages | 14 | 5 | 9 |
| Third Cinema | 14 | 8 | 6 |

## Main findings

1. **The strongest links are carried by people and paper, not by movement labels.** A screening someone attended, a school someone enrolled in, a contract or a lawsuit can be dated and checked. Neorealism's firmest links are of this kind: Ray in a London cinema in 1950, Bimal Roy at a 1952 festival, Latin American students at Rome's Centro Sperimentale.
2. **Hollywood is a source and a receiver.** It supplied the industrial template for many industries and took in Weimar, Swedish and French talent in the 1920s, exiles in the 1930s, and Hong Kong, Mexican and Australasian personnel from the 1990s.
3. **Most one-way arrows are loops.** *Red Harvest* led to *Yojimbo*, then *A Fistful of Dollars* (Toho sued and won), then *Sholay* and Tarantino. Melville and Scorsese shaped John Woo, who shaped *Reservoir Dogs* and Besson.
4. **Popular and art cinema travel on different channels.** Art cinema moves through festivals, criticism and schools. Popular cinema moves through distribution, dubbing, remakes and video. *Awaara* drew an estimated 100 million admissions in the USSR and was remade eight times in Turkey, yet such circuits barely register in festival-based canons.
5. **Festivals are brokers, and some became co-producers.** Funds such as the Hubert Bals Fund and Berlin's World Cinema Fund finance films from countries with weak industries, so festivals shape style as well as record it.
6. **Several textbook links are contested.**
   - Expressionism to film noir: Elsaesser calls the link an "imaginary" history, and "noir" is a French critics' label from 1946.
   - Neorealism as the origin of every new wave: it was a moment more than a school.
   - The French New Wave as parent of the Japanese one: Japan borrowed the name, and the movement began inside the Shochiku studio.
   - Sembène at VGIK: the fetched page has him at Gorky Film Studio under Mark Donskoy.

## Gaps and next steps

- **Thin coverage:** Central America, Lebanon, Syria, Iraq, the Gulf, East and Lusophone Africa, the Pacific, Indigenous Australian cinema.
- **Duplicated facts:** some facts sit on more than one node, for example German émigré links on both "German Expressionism" and "Weimar cinema".
- **Direction convention:** in the graph, a reaction-against link runs from the movement reacted against to the reactor. The full report lists the reacting movement first.

A sensible order of work is to check the 24 unverified leads against the named scholarship, replace Wikipedia citations with primary evidence (credits, contracts, enrolment records, trade press), fill the thin regions, and then run network measures such as brokerage by region, reciprocity and time lag.

## Materials

| Material | Location |
|---|---|
| Full report | `reports/World cinema influence network.md` |
| Research notes by region | `research_notes/World cinema influence network/*.md` |
| Graph (nodes and links) | `research_notes/World cinema influence network/network.json` |
| Node table | `research_notes/World cinema influence network/network_nodes.csv` |
| Link table | `research_notes/World cinema influence network/network_edges.csv` |
