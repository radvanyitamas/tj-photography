/**
 * A Supabase-galéria adatmodelljét és kliensét biztosítja.
 * Típusokat ad az albumokhoz és fotókhoz, kezeli a környezeti változókból
 * létrehozott klienst, valamint lekéri és albumok szerint csoportosítja a nyilvános képeket.
 */
import { createClient } from "@supabase/supabase-js";

export const GALLERY_BUCKET = "wedding-gallery";

export type AlbumRow = {
	id: string;
	title: string;
	location: string;
	sort_order: number;
	created_at: string;
};

export type PhotoRow = {
	id: string;
	album_id: string;
	storage_path: string | null;
	source_url: string | null;
	title: string;
	alt_text: string;
	sort_order: number;
	created_at: string;
};

type Database = {
	public: {
		Tables: {
			albums: {
				Row: AlbumRow;
				Insert: {
					id?: string;
					title: string;
					location?: string;
					sort_order?: number;
					created_at?: string;
				};
				Update: {
					title?: string;
					location?: string;
					sort_order?: number;
				};
				Relationships: [];
			};
			photos: {
				Row: PhotoRow;
				Insert: {
					id?: string;
					album_id: string;
					storage_path: string;
					source_url?: string | null;
					title?: string;
					alt_text?: string;
					sort_order?: number;
					created_at?: string;
				};
				Update: {
					title?: string;
					alt_text?: string;
					sort_order?: number;
				};
				Relationships: [];
			};
		};
		Views: Record<string, never>;
		Functions: {
			is_gallery_admin: {
				Args: Record<string, never>;
				Returns: boolean;
			};
		};
		Enums: Record<string, never>;
		CompositeTypes: Record<string, never>;
	};
};

const supabaseUrl = import.meta.env.PUBLIC_SUPABASE_URL;
const supabaseAnonKey = import.meta.env.PUBLIC_SUPABASE_ANON_KEY;

export const supabase = supabaseUrl && supabaseAnonKey
	? createClient<Database>(supabaseUrl, supabaseAnonKey)
	: null;

export type PublicGalleryPhoto = PhotoRow & { publicUrl: string };
export type PublicGalleryAlbum = AlbumRow & { photos: PublicGalleryPhoto[] };

/** Lekéri az albumokat és fotókat, albumonként csoportosítja a képeket, majd feloldja a nyilvános kép-URL-eket. */
export const fetchPublicGallery = async (): Promise<PublicGalleryAlbum[]> => {
	if (!supabase) throw new Error("Supabase is not configured.");

	const { data: albums, error: albumsError } = await supabase
		.from("albums")
		.select("id,title,location,sort_order,created_at")
		.order("sort_order", { ascending: true })
		.order("created_at", { ascending: true });

	if (albumsError) throw albumsError;
	if (!albums) throw new Error("Supabase returned no album data.");

	const { data: photos, error: photosError } = await supabase
		.from("photos")
		.select("id,album_id,storage_path,source_url,title,alt_text,sort_order,created_at")
		.order("sort_order", { ascending: true })
		.order("created_at", { ascending: true });

	if (photosError) throw photosError;
	if (!photos) throw new Error("Supabase returned no photo data.");

	// Az albumokat a hozzájuk tartozó fotókkal egészíti ki, a fotók publikus URL-jét is meghatározva.
	return albums.map((album) => ({
		...album,
		// Csak az aktuális albumhoz tartozó fotókat választja ki, majd publikus URL-lel egészíti ki őket.
		photos: photos
			.filter((photo) => photo.album_id === album.id)
			.map((photo) => {
				const publicUrl = photo.source_url ?? (photo.storage_path
					? supabase.storage.from(GALLERY_BUCKET).getPublicUrl(photo.storage_path).data.publicUrl
					: null);
				if (!publicUrl) throw new Error(`Photo ${photo.id} has no image source.`);
				return { ...photo, publicUrl };
			}),
	}));
};
