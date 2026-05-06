<!-- A -->,
for $artist in doc("System.xml")/SYSTEM/ARTISTS/ARTIST
return 
<ARTISTS_AND_ALBUMS>
    {
        $artist/@ID,
        $artist/NAME,
        $artist/GENRE,
        $artist/GROUP,
        $artist/DJ,
        $artist/SINGER
     }
     <ALBUMS>
        {
        for $album in $artist/ALBUMS/ALBUM
        return
            <ALBUM>
                <TITLE>{ $album/NAME/text() }</TITLE>
                <RELEASE_YEAR>{ $album/RELEASE_YEAR/text() }</RELEASE_YEAR>
            </ALBUM>
        }
     </ALBUMS>
</ARTISTS_AND_ALBUMS>,
     
<!-- B -->,
<TOP_CLIENTS_BY_RENT>
{
let $clients := doc("System.xml")/SYSTEM/CLIENTS/CLIENT
let $getTopClients :=
    for $client in $clients
    let $counter := count(doc("System.xml")/SYSTEM/RENTS/RENT[@ClientID  = $client/@ID])
    order by $counter descending
    return 
        <CLIENT ID="{$client/@ID}">
            <NAME>{ $client/NAME/text() }</NAME>
            <RENTS_NUM>{ $counter }</RENTS_NUM>
        </CLIENT>
  
 return $getTopClients[position() <= 3]
 }
</TOP_CLIENTS_BY_RENT>,

<!-- C -->,
let $rents := doc("System.xml")/SYSTEM/RENTS/RENT
let $cds := doc("System.xml")/SYSTEM/CDs/CD
let $albums := doc("System.xml")//ALBUM

return
<ALBUMS_HITS>
{
for $album in $albums
let $cdIDs := $cds[@AlbumID = $album/@ID]/@ID
let $filteredRents :=
    $rents[
        @CDID = $cdIDs and
        substring(FROM_DATE, 7, 4) = "2020" and
        number(substring(FROM_DATE, 1, 2)) >= 1 and
        number(substring(FROM_DATE, 1, 2)) <= 3
    ]
let $count := count($filteredRents)
where $count >= 3
return
    <ALBUM>
        <TITLE>{ $album/NAME/text() }</TITLE>
        <RENT_COUNT>{ $count }</RENT_COUNT>
    </ALBUM>
}
</ALBUMS_HITS>,

<!-- D -->,
let $rents := doc("System.xml")/SYSTEM/RENTS/RENT
let $cds := doc("System.xml")/SYSTEM/CDs/CD
let $albums := doc("System.xml")//ALBUM
let $clients := doc("System.xml")/SYSTEM/CLIENTS/CLIENT

let $mostRentedAlbum := 
    for $album in $albums
    let $cdIDs := $cds[@AlbumID = $album/@ID]/@ID
    let $counter := count($rents[@CDID = $cdIDs])
    order by $counter descending
    return 
        <AL>
            <ALBUM_INFO>{ $album} </ALBUM_INFO>
            <COUNT>{ $counter }</COUNT>)
        </AL>
        
let $topAlbum := data($mostRentedAlbum[1]//@ID)

let $topCDs := data($cds[@AlbumID = $topAlbum]/@ID)

let $rentsByClient :=
    for $client in distinct-values($rents[@CDID = $topCDs]/@ClientID)
    let $counter := count($rents[@CDID = $topCDs and @ClientID = $client])
    order by $counter descending
    return 
        <TOP_CLIENT>
            <CLIENT_ID>{ $client }</CLIENT_ID>
            <COUNT>{ $counter }</COUNT>
        </TOP_CLIENT>
        
 let $topClient := $clients[@ID = data($rentsByClient[1]//CLIENT_ID)]
 
 return
     <TOP_CLIENT_TOP_ALBUM>
        <CLIENT>
            {$topClient/@ID, 
            $topClient/* }
        </CLIENT>
        <ALBUM>
            {$mostRentedAlbum[1]/ALBUM_INFO/ALBUM/@ID,
            $mostRentedAlbum[1]/ALBUM_INFO/ALBUM/* }
        </ALBUM>
    </TOP_CLIENT_TOP_ALBUM>,
    
<!-- E -->,
let $rents := doc("System.xml")/SYSTEM/RENTS/RENT
let $cds := doc("System.xml")/SYSTEM/CDs/CD
let $albums := doc("System.xml")//ALBUM

return
<AVERAGE_RENTS_PER_ALBUM>
{
for $album in $albums
let $cdIDs := $cds[@AlbumID = $album/@ID]/@ID
let $numRents := count($rents[@CDID = $cdIDs])
let $numCDs := count($cdIDs)
let $average :=
    if ($numCDs > 0)
    then $numRents div $numCDs
    else 0
order by $average descending
return
    <ALBUM>
        <TITLE>{ $album/NAME/text() }</TITLE>
        <AVG_RENTS>{ round($average , 2)}</AVG_RENTS>
    </ALBUM>
}
</AVERAGE_RENTS_PER_ALBUM>,

<!-- F -->,
let $rents := doc("System.xml")/SYSTEM/RENTS/RENT
let $cds := doc("System.xml")/SYSTEM/CDs/CD
let $albums := doc("System.xml")//ALBUM

return
<PROFIT_PER_ALBUM>
{
for $album in $albums
let $cdIDs := $cds[@AlbumID = $album/@ID]/@ID

let $price :=
    number(replace($album/PRICE/text(), "\$", ""))

let $profit := sum(
    for $rent in $rents[@CDID = $cdIDs]
    return $price
)

return
    <ALBUM>
        <TITLE>{ $album/NAME/text() }</TITLE>
        <TOTAL_PROFIT>${ format-number($profit, "0.00") }</TOTAL_PROFIT>
    </ALBUM>
}
</PROFIT_PER_ALBUM>,

<!-- G -->,
let $artists := doc("System.xml")/SYSTEM/ARTISTS/ARTIST
let $cds := doc("System.xml")/SYSTEM/CDs/CD
let $rents := doc("System.xml")/SYSTEM/RENTS/RENT


let $result :=
  for $artist in $artists
  let $artistID := $artist/@ID
  where $artist/GROUP
  for $album in $artist/ALBUMS/ALBUM
  let $albumID := $album/@ID
  let $albumCDs := $cds[@AlbumID = $albumID]
  where some $cd in $albumCDs satisfies
        ($cd/OCCUPIED/text() = "0" or $cd/OCCUPIED/text() = "free")
  let $numRents := count($rents[@CDID = $albumCDs/@ID])
  order by $numRents descending
  return
    <RESULT>
      <GROUP_NAME>{ $artist/NAME/text() }</GROUP_NAME>
      <ALBUM_NAME>{ $album/NAME/text() }</ALBUM_NAME>
      <RENT_COUNT>{ $numRents }</RENT_COUNT>
    </RESULT>

return $result[1],

<!-- H -->,
let $clients := doc("System.xml")/SYSTEM/CLIENTS/CLIENT
let $rents := doc("System.xml")/SYSTEM/RENTS/RENT

for $client in $clients
where some $rent in $rents[@ClientID = $client/@ID and RETURN_DATE] satisfies
  (
    let $from := xs:date(
      concat(
        substring($rent/FROM_DATE, 7, 4), "-",
        substring($rent/FROM_DATE, 1, 2), "-",
        substring($rent/FROM_DATE, 4, 2)
      )
    )
    let $to := xs:date(
      concat(
        substring($rent/RETURN_DATE, 7, 4), "-",
        substring($rent/RETURN_DATE, 1, 2), "-",
        substring($rent/RETURN_DATE, 4, 2)
      )
    )
    return ($to - $from) < xs:dayTimeDuration("P10D")
  )
return
  <CLIENT>
    <ID>{ $client/@ID }</ID>
    <NAME>{ $client/NAME/text() }</NAME>
    <SURNAME>{ $client/SURNAME/text() }</SURNAME>
  </CLIENT>,
  
<!-- I -->,
let $clients := doc("System.xml")/SYSTEM/CLIENTS/CLIENT

for $client in $clients
let $clientRents := doc("System.xml")/SYSTEM/RENTS/RENT[@ClientID = $client/@ID]
let $artists := doc("System.xml")/SYSTEM/ARTISTS/ARTIST
let $cds := doc("System.xml")/SYSTEM/CDs/CD
let $favoriteArtist :=
  (
    for $artist in $artists
    let $artistAlbumIDs := $artist/ALBUMS/ALBUM/@ID
    let $artistCDIDs := $cds[@AlbumID = $artistAlbumIDs]/@ID
    let $numRents := count($clientRents[@CDID = $artistCDIDs])
    where $numRents > 0
    order by $numRents descending
    return $artist
  )[1]
return
  <CLIENT_FAVORITE>
    <CLIENT>
      <ID>{ $client/@ID }</ID>
      <NAME>{ $client/NAME/text() }</NAME>
      <SURNAME>{ $client/SURNAME/text() }</SURNAME>
    </CLIENT>
    <FAVORITE_ARTIST>
      { if ($favoriteArtist) then (
          <ID>{ $favoriteArtist/@ID }</ID>,
          <NAME>{ $favoriteArtist/NAME/text() }</NAME>,
          <COUNTRY>{ $favoriteArtist/COUNTRY/text() }</COUNTRY>,
          for $g in $favoriteArtist/GENRE
          return <GENRE>{ $g/text() }</GENRE>
        )
        else <NONE/>
      }
    </FAVORITE_ARTIST>
  </CLIENT_FAVORITE>,
  
<!-- J -->,
let $clients := doc("System.xml")/SYSTEM/CLIENTS/CLIENT
let $rents := doc("System.xml")/SYSTEM/RENTS/RENT
let $artists := doc("System.xml")/SYSTEM/ARTISTS/ARTIST
let $cds := doc("System.xml")/SYSTEM/CDs/CD

let $favorites :=
for $client in $clients
let $clientRents := $rents[@ClientID = $client/@ID]

let $fav :=
(
  for $artist in $artists
  let $artistAlbumIDs := $artist/ALBUMS/ALBUM/@ID
  let $artistCDIDs := $cds[@AlbumID = $artistAlbumIDs]/@ID
  let $numRents := count($clientRents[@CDID = $artistCDIDs])
  where $numRents > 0
  order by $numRents descending
  return $artist/@ID
)[1]
where exists($fav)
return $fav

let $mostPopular :=
for $artistID in distinct-values($favorites)
let $counter := count($favorites[. = $artistID])
order by $counter descending
return
    <A>
        <ID>{ $artistID }</ID>
        <COUNT>{ $counter }</COUNT>
    </A>

let $topID := $mostPopular[1]/ID
let $topArtist := $artists[@ID = $topID]

return
<MOST_FAVORITE_ARTIST>
    <ARTIST>
        { $topArtist/* }
    </ARTIST>
</MOST_FAVORITE_ARTIST>,

<!-- K -->,
declare function local:monthlyReport($month as xs:integer, $year as xs:integer)
{
    let $rents := doc("System.xml")/SYSTEM/RENTS/RENT
    let $cds := doc("System.xml")/SYSTEM/CDs/CD
    let $artists := doc("System.xml")/SYSTEM/ARTISTS/ARTIST
    let $albums := doc("System.xml")//ALBUM

    let $filteredRents :=
        $rents[
            substring(FROM_DATE, 7, 4) = string($year) and
            number(substring(FROM_DATE, 1, 2)) = $month
        ]
    return
    
    <MONTHLY_REPORT month="{$month}" year="{$year}">
    
    {
        for $artist in $artists
        let $albumsData :=
            for $album in $albums
                let $cdIDs := $cds[@AlbumID = $album/@ID]/@ID
                let $albumRents := $filteredRents[@CDID = $cdIDs]
                let $counter := count($albumRents)
                where $counter > 0
                let $price := number(replace($album/PRICE, "\$", ""))
                let $profit := $counter * $price
                return
                <ALBUM>
                    <TITLE>{ $album/NAME/text() }</TITLE>
                    <RENT_COUNT>{ $counter }</RENT_COUNT>
                    <PROFIT>{ format-number($profit, "0.00") }</PROFIT>
                </ALBUM>

        where exists($albumsData)

        return
            <ARTIST>
                <NAME>{ $artist/NAME/text() }</NAME>
                { $albumsData }
            </ARTIST>
    }
    </MONTHLY_REPORT>
};

local:monthlyReport(2, 2020)








