xquery version "1.0";

declare variable $artists := doc("Artists.xml")/ARTISTS;
declare variable $albums := doc("Albums.xml")/ALBUMS;
declare variable $catalog := doc("CatalogCD.xml")/CATALOG;
declare variable $clients := doc("Clients.xml")/CLIENTS;
declare variable $rents := doc("Rent.xml")/RENTS;
declare variable $groups := doc("Groups.xml")/GROUPS;
declare variable $singers := doc("Singers.xml")/SINGERS;
declare variable $djs := doc("DJ.xml")/DJS;

<SYSTEM>

  <ARTISTS>
  {
    for $artist in $artists/ARTIST
    let $id := $artist/@ID
    return
      <ARTIST ID="{$id}">
        <NAME>{ $artist/NAME/text() }</NAME>
        <COUNTRY>{ $artist/COUNTRY/text() }</COUNTRY>
        { for $g in $artist/GENRE
          return <GENRE>{ $g/text() }</GENRE>
        }
        {
          let $group  := $groups/GROUP[@ID = $id]
          let $singer := $singers/SINGER[@ID = $id]
          let $dj     := $djs/DJ[@ID = $id]
          return
            if ($group) then
              <GROUP>
                <YEAR_FORMED>{ $group/YEAR_FORMED/text() }</YEAR_FORMED>
                <NUMBER_OF_MEMBERS>{ $group/NUMBER_OF_MEMBERS/text() }</NUMBER_OF_MEMBERS>
              </GROUP>
            else if ($singer) then
              <SINGER>
                <YEAR_STARTED_PERFORMING>{ $singer/YEAR_STARTED_PERFORMING/text() }</YEAR_STARTED_PERFORMING>
                { if ($singer/YEAR_OF_BIRTH)
                  then <YEAR_OF_BIRTH>{ $singer/YEAR_OF_BIRTH/text() }</YEAR_OF_BIRTH>
                  else () }
              </SINGER>
            else if ($dj) then
              <DJ>
                <YEAR_STARTED_PERFORMING>{ $dj/YEAR_STARTED_PERFORMING/text() }</YEAR_STARTED_PERFORMING>
                { if ($dj/NET_WORTH)
                  then <NET_WORTH>{ $dj/NET_WORTH/text() }</NET_WORTH>
                  else () }
                { if ($dj/YEAR_OF_BIRTH)
                  then <YEAR_OF_BIRTH>{ $dj/YEAR_OF_BIRTH/text() }</YEAR_OF_BIRTH>
                  else () }
              </DJ>
            else ()
        }
        <ALBUMS>
        {
          for $album in $albums/ALBUM[@ARTIST_ID = $id]
          return
            <ALBUM ID="{ $album/@ID }" ArtistID="{ $id }">
              <NAME>{ $album/NAME/text() }</NAME>
              { if ($album/RELEASE_YEAR)
                then <RELEASE_YEAR>{ $album/RELEASE_YEAR/text() }</RELEASE_YEAR>
                else () }
              <PRICE>{ $album/PRICE/text() }</PRICE>
            </ALBUM>
        }
        </ALBUMS>
      </ARTIST>
  }
  </ARTISTS>

  <RENTS>
  {
    for $rent in $rents/RENT
    return
      <RENT ID="{ $rent/@ID }"
            ClientID="{ $rent/@CLIENT_ID }"
            CDID="{ $rent/@CD_ID }">
        <FROM_DATE>{ $rent/FROM_DATE/text() }</FROM_DATE>
        { if ($rent/RETURN_STATE)
          then <RETURN_STATE>{ $rent/RETURN_STATE/text() }</RETURN_STATE>
          else () }
        { if ($rent/RETURN_DATE)
          then <RETURN_DATE>{ $rent/RETURN_DATE/text() }</RETURN_DATE>
          else () }
      </RENT>
  }
  </RENTS>

  <CDs>
  {
    for $cd in $catalog/CD
    return
      <CD ID="{ $cd/@ID }" AlbumID="{ $cd/@ALBUM_ID }">
        <OCCUPIED>{ $cd/OCCUPIED/text() }</OCCUPIED>
        <STATE>{ $cd/STATE/text() }</STATE>
      </CD>
  }
  </CDs>

  <CLIENTS>
  {
    for $client in $clients/CLIENT
    return
      <CLIENT ID="{ $client/@ID }">
        <NAME>{
          if ($client/NAME) then $client/NAME/text()
          else $client/BASIC_INFO/NAME/text()
        }</NAME>
        <SURNAME>{
          if ($client/SURNAME) then $client/SURNAME/text()
          else $client/BASIC_INFO/SURNAME/text()
        }</SURNAME>
        {
          let $addr :=
            if ($client/ADDRESS) then $client/ADDRESS
            else $client/BASIC_INFO/ADDRESS
          return
            if ($addr/STREET) then
              <ADDRESS>
                <detailAddress>
                  <street>{ normalize-space($addr/STREET/text()) }</street>
                  <number>{ normalize-space($addr/NUMBER/text()) }</number>
                </detailAddress>
              </ADDRESS>
            else if (normalize-space($addr) != '') then
              <ADDRESS>
                <simpleAddress>{ normalize-space($addr/text()) }</simpleAddress>
              </ADDRESS>
            else ()
        }
        <EMAIL>{ $client/EMAIL/text() }</EMAIL>
        { for $p in $client/PHONE_NUMBER
          where normalize-space($p/text()) != ''
          return <PHONE_NUMBER>{ $p/text() }</PHONE_NUMBER>
        }
      </CLIENT>
  }
  </CLIENTS>

</SYSTEM>