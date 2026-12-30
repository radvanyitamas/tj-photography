/**
 * Böngészőoldali képtömörítő segédmodul.
 * A feltöltés előtt legfeljebb 2400 képpontos JPEG-et készít,
 * és a méretet a megadott fájlméretkorlát alatt tartja.
 */
export const MAX_COMPRESSED_IMAGE_SIZE = 500 * 1024;

// Az átméretezett kép hosszabbik oldala ennél nem lehet nagyobb.
const MAX_IMAGE_DIMENSION = 2400;
// A tömörítés minőségi próbái csökkenő sorrendben futnak.
const JPEG_QUALITIES = [0.82, 0.72, 0.62, 0.52];

/** A képet dekódolja, majd több méret- és minőségbeállítással tömörített JPEG-et készít belőle. */
export const compressImage = async (file: File): Promise<File> => {
	const bitmap = await createImageBitmap(file);
	try {
		const scale = Math.min(1, MAX_IMAGE_DIMENSION / Math.max(bitmap.width, bitmap.height));
		let width = Math.max(1, Math.round(bitmap.width * scale));
		let height = Math.max(1, Math.round(bitmap.height * scale));
		const canvas = document.createElement("canvas");

		for (let resizeAttempt = 0; resizeAttempt < 16; resizeAttempt += 1) {
			canvas.width = width;
			canvas.height = height;
			const context = canvas.getContext("2d");
			if (!context) throw new Error("A böngésző nem tudta előkészíteni a képtömörítést.");
			context.fillStyle = "#fff";
			context.fillRect(0, 0, width, height);
			context.drawImage(bitmap, 0, 0, width, height);

			for (const quality of JPEG_QUALITIES) {
				const compressedBlob = await new Promise<Blob>((resolve, reject) => {
					// A vászon JPEG-ként kódolt eredményét továbbadja, vagy hibát jelez, ha a kódolás sikertelen.
					canvas.toBlob((blob) => {
						if (blob) resolve(blob);
						else reject(new Error("A kép tömörítése nem sikerült."));
					}, "image/jpeg", quality);
				});
				if (compressedBlob.size <= MAX_COMPRESSED_IMAGE_SIZE) {
					const compressedName = `${file.name.replace(/\.[^.]+$/, "")}.jpg`;
					return new File([compressedBlob], compressedName, {
						type: "image/jpeg",
						lastModified: file.lastModified,
					});
				}
			}

			if (width === 1 && height === 1) break;
			width = Math.max(1, Math.floor(width * 0.8));
			height = Math.max(1, Math.floor(height * 0.8));
		}

		throw new Error(`A(z) ${file.name} képet nem sikerült 500 KB alá tömöríteni.`);
	} finally {
		bitmap.close();
	}
};
